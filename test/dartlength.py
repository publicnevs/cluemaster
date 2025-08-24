import os

def count_lines_in_file(filepath):
    try:
        with open(filepath, 'r', encoding='utf-8') as f:
            return sum(1 for _ in f)
    except Exception as e:
        print(f"Fehler beim Lesen von {filepath}: {e}")
        return 0


def find_dart_files(base_path):
    dart_files = []
    for root, _, files in os.walk(base_path):
        for file in files:
            if file.endswith(".dart"):
                full_path = os.path.join(root, file)
                dart_files.append(full_path)
    return dart_files


def main():
    project_path = os.path.abspath(".")  # aktuelles Verzeichnis
    dart_files = find_dart_files(project_path)

    file_line_counts = [(f, count_lines_in_file(f)) for f in dart_files]
    file_line_counts.sort(key=lambda x: x[1], reverse=True)

    print("Top 10 längste Dart-Dateien (nach Zeilen):")
    print("=" * 60)
    for i, (filename, lines) in enumerate(file_line_counts[:10], 1):
        rel_path = os.path.relpath(filename, project_path)
        print(f"{i:2}. {rel_path:60} {lines} Zeilen")


if __name__ == "__main__":
    main()
