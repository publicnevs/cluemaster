#!/usr/bin/env python3
"""
PROJECT SNAPSHOT for LLM handover (mit Zeitstempel + Statistik)
- Erstellt:
  - {YYYYMMDD_HHMMSS}_TREE.md (kompakter Verzeichnisbaum)
  - {YYYYMMDD_HHMMSS}_PROJECT_SNAPSHOT_partN.md (verkettete Inhalte, gechunked)
  - Am Ende der Snapshots: Statistik (Dateien, Zeilen, Zeichen, nach Endung, und Paket-/Build-Infos)
"""
import os, sys, io, time, re, subprocess
from pathlib import Path
from typing import Dict, Tuple, List

# --- Einstellungen ---
ROOT = Path(__file__).resolve().parent.parent # Repo-Root = Ordner über /tools
OUT_DIR = Path("C:/Users/mail2/snap")
TS = time.strftime("%Y%m%d_%H%M%S")            # Zeitstempel für Dateinamen-Prefix
TREE_FILE = OUT_DIR / f"{TS}_TREE.md"

# Ordner ausschließen
EXCLUDE_DIRS = {
    ".git", ".idea", ".vscode", ".dart_tool", ".gradle", "build",
    "ios/Pods", "android/.gradle", "android/app/build", "node_modules"
}

# Dateiendungen, die typischerweise für Flutter/Android relevant sind
INCLUDE_EXTS = {
    ".dart", ".yaml", ".yml", ".md", ".txt",
    ".json", ".xml", ".properties",
    ".gradle", ".kts", ".pro", ".sh", ".bat",
    ".kt", ".java"
}

# Maximale Größen
MAX_BYTES_PER_FILE = 120_000        # 120 KB pro Datei
MAX_BYTES_PER_SNAPSHOT = 1_200_000  # 1.2 MB pro Snapshot (Chunking)

# Zusätzliche Ignore-Dateien (optional): .gptignore funktioniert wie .gitignore light
EXTRA_IGNORES = set()
_gpt = ROOT / ".gptignore"
if _gpt.exists():
    for line in _gpt.read_text(encoding="utf-8", errors="ignore").splitlines():
        s = line.strip()
        if s and not s.startswith("#"):
            EXTRA_IGNORES.add(s)

# ------------------------
# Hilfsfunktionen: Auswahl
# ------------------------
def is_binary_like(p: Path) -> bool:
    # einfache Heuristik: bekannte Binär-Endungen
    BIN_EXTS = {".png", ".jpg", ".jpeg", ".gif", ".webp", ".ico",
                ".aab", ".apk", ".so", ".keystore", ".bin", ".pdf",
                ".ttf", ".otf", ".mp3", ".wav", ".mp4", ".zip"}
    return p.suffix.lower() in BIN_EXTS

def should_skip_dir(p: Path) -> bool:
    # Treffer, wenn ein Teilpfad in EXCLUDE_DIRS ist (robust gegen verschachtelte Pfade)
    try:
        rel_parts = list(p.relative_to(ROOT).parts)
    except ValueError:
        return False
    parts = set()
    acc = []
    for part in rel_parts:
        acc.append(part)
        parts.add("/".join(acc))
        parts.add(part)
    return any(d in parts for d in EXCLUDE_DIRS)

def matches_extra_ignore(p: Path) -> bool:
    # sehr einfache Glob-Prüfung (Suffix-/Teilstring-Matches)
    rel = str(p.relative_to(ROOT)).replace("\\", "/")
    for pat in EXTRA_IGNORES:
        if pat.endswith("/"):
            if rel.startswith(pat):
                return True
        elif pat.startswith("*."):
            if rel.lower().endswith(pat[1:].lower()):
                return True
        else:
            if pat in rel:
                return True
    return False

def current_git_rev():
    try:
        rev = subprocess.check_output(["git", "rev-parse", "--short", "HEAD"], cwd=ROOT, timeout=3)
        return rev.decode().strip()
    except Exception:
        return None

def gather_files() -> List[Path]:
    files: List[Path] = []
    for dirpath, dirnames, filenames in os.walk(ROOT):
        d = Path(dirpath)

        # Filter Ordner in-place (verhindert Descend)
        pruned = []
        for name in list(dirnames):
            sub = d / name
            if should_skip_dir(sub):
                continue
            pruned.append(name)
        dirnames[:] = pruned

        for fn in filenames:
            p = d / fn
            # Out dir & Skript selbst nicht exportieren
            if OUT_DIR in p.parents or p == Path(__file__):
                continue
            if matches_extra_ignore(p):
                continue
            if is_binary_like(p):
                continue
            if p.suffix.lower() not in INCLUDE_EXTS:
                continue
            files.append(p)
    files.sort()
    return files

def safe_read_text(p: Path, limit=MAX_BYTES_PER_FILE) -> Tuple[str, bool]:
    try:
        data = p.read_bytes()
        truncated = False
        if len(data) > limit:
            data = data[:limit]
            truncated = True
        text = data.decode("utf-8", errors="replace")
        return text, truncated
    except Exception as e:
        return f"<<READ ERROR: {e}>>", True

# -----------------------------
# Statistik & Metadaten-Parsing
# -----------------------------
def count_lines_and_chars(text: str) -> Tuple[int, int]:
    if not text:
        return 0, 0
    # Zeilen robust zählen (auch wenn kein trailing \n)
    lines = text.count("\n") + (0 if text.endswith("\n") else 1)
    if text.strip() == "":
        lines = 0
    return lines, len(text)

def _strip_yaml_comments(lines: List[str]) -> List[str]:
    out = []
    for ln in lines:
        # Inline-Comments naiv entfernen (nicht in Strings unterscheiden – reicht hier)
        if "#" in ln:
            ln = ln.split("#", 1)[0]
        out.append(ln.rstrip())
    return out

def parse_pubspec(pubspec_path: Path) -> Dict[str, object]:
    """Sehr einfache YAML-Analyse: Name, Version, SDK, deps/dev_deps Count & Liste."""
    info = {
        "exists": False, "name": None, "version": None, "sdk": None,
        "dependencies": [], "dev_dependencies": []
    }
    if not pubspec_path.exists():
        return info
    info["exists"] = True

    text, _ = safe_read_text(pubspec_path, limit=1_000_000)
    lines = _strip_yaml_comments(text.splitlines())
    current = None
    base_indent = None

    def add_dep(lst, key, value):
        key = (key or "").strip()
        value = (value or "").strip()
        if key:
            if value:
                lst.append(f"{key}: {value}")
            else:
                lst.append(key)

    for i, raw in enumerate(lines):
        ln = raw.rstrip("\n")
        # name / version / sdk auslesen
        m_name = re.match(r"^\s*name\s*:\s*(.+)$", ln)
        if m_name and not info["name"]:
            info["name"] = m_name.group(1).strip()

        m_ver = re.match(r"^\s*version\s*:\s*(.+)$", ln)
        if m_ver and not info["version"]:
            info["version"] = m_ver.group(1).strip()

        # flutter/dart sdk:
        m_sdk = re.match(r"^\s*sdk\s*:\s*(.+)$", ln)
        if m_sdk and not info["sdk"]:
            info["sdk"] = m_sdk.group(1).strip()

        # Blockerkennung
        m_block = re.match(r"^(\s*)(dependencies|dev_dependencies)\s*:\s*$", ln)
        if m_block:
            current = m_block.group(2)
            base_indent = len(m_block.group(1))
            continue

        # innerhalb eines Blocks Einträge erkennen: "  foo: ^1.2.3" oder "  foo:"
        if current in ("dependencies", "dev_dependencies"):
            # Abbruch, wenn geringere Einrückung => Block Ende
            indent = len(ln) - len(ln.lstrip(" "))
            if indent <= base_indent or ln.strip() == "":
                current = None
                base_indent = None
                continue
            # key: value
            m_item = re.match(r"^\s*([A-Za-z0-9_\-\.]+)\s*:\s*(.+)$", ln)
            if m_item:
                key = m_item.group(1)
                val = m_item.group(2).strip()
                # Spezialfall verschachtelte Maps (z.B. path: xyz / git: …) -> nur key aufnehmen
                if val in ("|", ">", "") or val.endswith(":"):
                    add_dep(info[current], key, "")
                else:
                    add_dep(info[current], key, val)
            else:
                # evtl. reine Schlüsselzeile ohne Doppelpunkt (selten) -> ignorieren
                pass

    return info

_GRADLE_DEP_RE = re.compile(r'^\s*(implementation|api|compileOnly|runtimeOnly|testImplementation|androidTestImplementation)\s*\(?\s*["\']([^"\']+)["\']\s*\)?')
_KTS_DEP_RE    = re.compile(r'^\s*(implementation|api|compileOnly|runtimeOnly|testImplementation|androidTestImplementation)\s*\(\s*["\']([^"\']+)["\']\s*\)')

def parse_gradle_dependencies(gradle_path: Path) -> Dict[str, object]:
    """Zählt einfache Gradle/KTS dependency-Einträge."""
    info = {"exists": False, "count": 0, "coords": []}
    if not gradle_path.exists():
        return info
    info["exists"] = True
    text, _ = safe_read_text(gradle_path, limit=1_000_000)
    lines = text.splitlines()
    for ln in lines:
        ln2 = ln.strip()
        m = _GRADLE_DEP_RE.match(ln2) or _KTS_DEP_RE.match(ln2)
        if m:
            coord = m.group(2)
            info["coords"].append(coord)
    info["count"] = len(info["coords"])
    return info

def collect_stats(files: List[Path]) -> Dict[str, object]:
    stats = {
        "files": len(files),
        "lines": 0,
        "chars": 0,
        "by_ext": {},                 # {".dart": count, ...}
        "special": [],                # wichtige Dateien (existierend)
        "pubspec": {},                # pubspec-Infos
        "android_app_build": {},      # android/app/build.gradle(.kts)
        "android_root_build": {},     # android/build.gradle(.kts)
        "android_settings": {},       # android/settings.gradle(.kts)
    }
    for p in files:
        content, _ = safe_read_text(p)
        l, c = count_lines_and_chars(content)
        stats["lines"] += l
        stats["chars"] += c
        ext = p.suffix.lower() or "<none>"
        stats["by_ext"][ext] = stats["by_ext"].get(ext, 0) + 1

    # Special files sammeln
    def _maybe(path: Path, label: str):
        if path.exists():
            stats["special"].append(str(path.relative_to(ROOT)))

    pubspec_path = ROOT / "pubspec.yaml"
    _maybe(pubspec_path, "pubspec.yaml")

    android_dir = ROOT / "android"
    app_dir = android_dir / "app"
    build_gradle_app = app_dir / "build.gradle"
    build_gradle_kts_app = app_dir / "build.gradle.kts"
    build_gradle_root = android_dir / "build.gradle"
    build_gradle_kts_root = android_dir / "build.gradle.kts"
    settings_gradle = android_dir / "settings.gradle"
    settings_gradle_kts = android_dir / "settings.gradle.kts"

    for p in [build_gradle_app, build_gradle_kts_app, build_gradle_root, build_gradle_kts_root, settings_gradle, settings_gradle_kts]:
        _maybe(p, p.name)

    # Inhalte parsen
    stats["pubspec"] = parse_pubspec(pubspec_path)
    # Gradle abh. zählen
    stats["android_app_build"] = parse_gradle_dependencies(build_gradle_app if build_gradle_app.exists() else build_gradle_kts_app)
    stats["android_root_build"] = parse_gradle_dependencies(build_gradle_root if build_gradle_root.exists() else build_gradle_kts_root)

    # settings.gradle(.kts) – Anzahl include() / includeBuild / pluginManagement grob erfassen
    sett = {"exists": False, "includes": 0, "includeBuild": 0}
    sg = settings_gradle if settings_gradle.exists() else settings_gradle_kts
    if sg.exists():
        sett["exists"] = True
        txt, _ = safe_read_text(sg, limit=1_000_000)
        sett["includes"] = len(re.findall(r'^\s*include\s*\(', txt, flags=re.M))
        sett["includeBuild"] = len(re.findall(r'^\s*includeBuild\s*\(', txt, flags=re.M))
    stats["android_settings"] = sett

    return stats

def format_stats(stats: Dict[str, object]) -> str:
    lines = []
    lines.append("\n---\n# Export Statistics\n")
    lines.append(f"- Files: {stats['files']}")
    lines.append(f"- Total lines: {stats['lines']}")
    lines.append(f"- Total characters: {stats['chars']}")

    # By extension
    lines.append("\n## By file extension")
    for ext, count in sorted(stats["by_ext"].items(), key=lambda x: (x[0] != ".dart", x[0])):  # bevorzugt .dart zuerst
        lines.append(f"- {ext}: {count}")

    # Pubspec
    pub = stats.get("pubspec", {})
    if pub.get("exists"):
        lines.append("\n## pubspec.yaml")
        if pub.get("name"):    lines.append(f"- name: {pub['name']}")
        if pub.get("version"): lines.append(f"- version: {pub['version']}")
        if pub.get("sdk"):     lines.append(f"- sdk: {pub['sdk']}")
        dep_count = len(pub.get("dependencies", []))
        dev_dep_count = len(pub.get("dev_dependencies", []))
        lines.append(f"- dependencies: {dep_count}")
        lines.append(f"- dev_dependencies: {dev_dep_count}")
        # Optional: kurze Liste (max. 20) – danach "…"
        show = pub.get("dependencies", [])[:20]
        if show:
            lines.append("- deps (sample):")
            for d in show:
                lines.append(f"  - {d}")
            if dep_count > 20:
                lines.append(f"  - … (+{dep_count-20} weitere)")

    # Gradle
    appb = stats.get("android_app_build", {})
    if appb.get("exists"):
        lines.append("\n## android/app/build.gradle(.kts)")
        lines.append(f"- dependencies: {appb.get('count', 0)}")
        if appb.get("coords"):
            sample = appb["coords"][:15]
            lines.append("- coordinates (sample):")
            for c in sample:
                lines.append(f"  - {c}")
            if len(appb["coords"]) > 15:
                lines.append(f"  - … (+{len(appb['coords'])-15} weitere)")

    rootb = stats.get("android_root_build", {})
    if rootb.get("exists"):
        lines.append("\n## android/build.gradle(.kts)")
        lines.append(f"- dependencies: {rootb.get('count', 0)}")

    sett = stats.get("android_settings", {})
    if sett.get("exists"):
        lines.append("\n## android/settings.gradle(.kts)")
        lines.append(f"- include(): {sett.get('includes', 0)}")
        lines.append(f"- includeBuild(): {sett.get('includeBuild', 0)}")

    # Special files
    if stats["special"]:
        lines.append("\n## Special files (present)")
        for s in sorted(stats["special"]):
            lines.append(f"- {s}")

    return "\n".join(lines) + "\n"

# ----------------------
# Writer: Tree & Content
# ----------------------
def write_tree_md(files: List[Path]):
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    from collections import defaultdict
    by_dir = defaultdict(list)
    for f in files:
        by_dir[str(f.parent.relative_to(ROOT)) or "."].append(f)

    lines = []
    lines.append(f"# Project Tree – {time.strftime('%Y-%m-%d %H:%M:%S')}")
    gitrev = current_git_rev()
    if gitrev:
        lines.append(f"- Git rev: `{gitrev}`")
    lines.append("")
    def rel(p: Path) -> str:
        return str(p.relative_to(ROOT)).replace("\\", "/")

    for folder in sorted(by_dir.keys()):
        lines.append(f"## {folder}")
        for f in by_dir[folder]:
            try:
                size = f.stat().st_size
            except Exception:
                size = 0
            lines.append(f"- {rel(f)} ({size} B)")
        lines.append("")

    # Mit Zeitstempel im Dateinamen (Prefix)
    (OUT_DIR / f"{TS}_TREE.md").write_text("\n".join(lines), encoding="utf-8")

def write_snapshots(files: List[Path]):
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    part_idx = 1
    buf = io.StringIO()
    total = 0

    header = []
    header.append(f"# Project Snapshot – {time.strftime('%Y-%m-%d %H:%M:%S')}")
    gitrev = current_git_rev()
    if gitrev:
        header.append(f"- Git rev: `{gitrev}`")
    header.append("- Export format: one fenced section per file (`path` + content).")
    header.append("")
    buf.write("\n".join(header))

    def flush_part(include_stats: bool = False):
        nonlocal part_idx, buf, total
        out_path = OUT_DIR / f"{TS}_PROJECT_SNAPSHOT_part{part_idx}.md"
        out_text = buf.getvalue()
        if include_stats:
            # Am Ende des letzten Parts anhängen
            files_stats = collect_stats(files)
            out_text += format_stats(files_stats)
        out_path.write_text(out_text, encoding="utf-8")
        part_idx += 1
        buf = io.StringIO()
        total = 0
        buf.write("\n".join(header))

    for p in files:
        rel = str(p.relative_to(ROOT)).replace("\\", "/")
        content, truncated = safe_read_text(p)
        section = []
        section.append(f"\n---\n## {rel}\n")
        if truncated:
            section.append(f"_Note: truncated to {MAX_BYTES_PER_FILE} bytes._\n")
        section.append("```")
        section.append(content.rstrip("\n"))
        section.append("```\n")
        section_text = "\n".join(section)
        size = len(section_text.encode("utf-8"))

        # Wenn voll, dann aktuelles Part flushen (ohne Stats), neues öffnen
        if total + size > MAX_BYTES_PER_SNAPSHOT and total > 0:
            flush_part(include_stats=False)
        buf.write(section_text)
        total += size

    # final flush – mit Statistik am Ende
    flush_part(include_stats=True)

def main():
    files = gather_files()
    write_tree_md(files)
    write_snapshots(files)
    print(f"Export geschrieben nach: {OUT_DIR} (Prefix {TS}_*.md)")

if __name__ == "__main__":
    main()
