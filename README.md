# ClueMaster - Die interaktive Rallye & Schnitzeljagd-App

Willkommen bei ClueMaster! Dieses Flutter-Projekt ist eine vielseitige und moderne Anwendung zur Erstellung und Durchführung von interaktiven Rallyes & Schnitzeljagden. Ob für Kindergeburtstage, Teambuilding-Events oder einfach nur zum Spaß mit Freunden – ClueMaster verwandelt jede Umgebung in ein spannendes Abenteuer.

## 🚀 Projektbeschreibung

ClueMaster ist in zwei Hauptbereiche unterteilt: eine intuitive Benutzeroberfläche für die Spieler und einen leistungsstarken, passwortgeschützten Admin-Bereich für den Organisator der Rallye & Schnitzeljagd.

Das Ziel der App ist es, eine vollständig digitale und medienreiche Rallye & Schnitzeljagd zu ermöglichen, bei der Hinweise nicht nur aus Text, sondern auch aus Bildern, Audio- und Videobotschaften bestehen können. Zusätzlich können Hinweise mit interaktiven Rätseln verknüpft werden, um das Erlebnis noch herausfordernder zu gestalten.

## ✨ Features

### Für Spieler:
- **Einfache Code-Eingabe**: Spieler geben einen Code ein, um den nächsten Hinweis freizuschalten.
- **QR-Code-Scanner**: Alternativ kann ein an der Station versteckter QR-Code gescannt werden, um Tippfehler zu vermeiden.
- **Multimedia-Hinweise**: Hinweise können als Text, Bild, Audioaufnahme oder sogar als kurzes Video angezeigt werden.
- **Interaktive Rätsel**: An Hinweise können Fragen geknüpft sein, die erst richtig beantwortet werden müssen, um den Hinweis als "gelöst" zu markieren.
- **Fortschrittsanzeige**: Eine Liste zeigt alle bereits gefundenen und gelösten Hinweise an.
- **GPS-Navigation**: Einige Hinweise können GPS-basiert sein und erfordern, dass der Spieler einen bestimmten Ort erreicht.
- **Inventar**: Spieler können während der Jagd Gegenstände finden und in ihrem Inventar verwalten.

### Für den Organisator (Admin-Bereich):
- **Passwortgeschützt**: Sicherer Zugang zur Verwaltung der Schnitzeljagd.
- **Vollständige Hinweis-Verwaltung**: Hinweise können direkt in der App erstellt, bearbeitet und gelöscht werden.
- **Flexible Hinweis-Typen**: Volle Unterstützung für Text, Bild, Audio, Video und optionale Rätsel.
- **Dynamische Medien**: Bilder können aus der Galerie oder direkt von der Kamera aufgenommen werden. Audio kann direkt in der App aufgezeichnet und Videos aus der Galerie ausgewählt werden.
- **Spiel zurücksetzen**: Mit einem Klick können alle Hinweise auf "ungelöst" zurückgesetzt werden, um die Schnitzeljagd erneut zu starten.
- **Hunt-Verwaltung**: Erstellen und verwalten Sie mehrere Schnitzeljagden.
- **Geofence-Editor**: Erstellen und bearbeiten Sie GPS-Zonen für standortbasierte Hinweise.
- **Import/Export**: Sichern Sie Ihre erstellten Schnitzeljagden oder teilen Sie sie mit anderen.

## 🛠️ Wie der Code funktioniert (Architektur)

Das Projekt ist in einer sauberen und erweiterbaren Ordnerstruktur organisiert, um die Wartung zu erleichtern.

- **`lib/main.dart`**: Der Einstiegspunkt der Anwendung. Hier werden das App-Theme und die grundlegende Navigation initialisiert.

- **`lib/data/models/`**: Das Herzstück der App. Dieser Ordner definiert die Datenmodelle für die App:
  - **`hunt.dart`**: Definiert die gesamte Schnitzeljagd, einschließlich Titel, Beschreibung und einer Liste von Hinweisen.
  - **`clue.dart`**: Definiert das `Clue`-Objekt, den "Bauplan" für jeden Hinweis.
  - **`item.dart`**: Definiert die Gegenstände, die Spieler während der Jagd finden können.

- **`lib/data/repositories/`**: Dieser Ordner ist für die Datenverwaltung zuständig:
  - **`hunt_repository.dart`**: Das "Gehirn" der Datenverwaltung. Dieser Service ist dafür verantwortlich, die `hunts.json`-Datei aus dem Gerätespeicher zu lesen und wieder dorthin zu schreiben. Er sorgt dafür, dass alle Änderungen persistent gespeichert werden.
  - **`settings_repository.dart`**: Verwaltet die Einstellungen der App.

- **`lib/core/services/`**: Enthält verschiedene Dienste, die in der gesamten App verwendet werden, z. B.:
  - **`ai_service.dart`**: Integriert KI-Funktionen zur Generierung von Inhalten.
  - **`sound_service.dart`**: Verwaltet die Wiedergabe von Soundeffekten und Hintergrundmusik.
  - **`import_export_service.dart`**: Kümmert sich um den Import und Export von Jagden.

- **`lib/features/`**: Dieser Ordner enthält die Benutzeroberfläche, aufgeteilt nach Funktionen:
  - **`home/`**: Der Startbildschirm für die Spieler mit Code-Eingabe und QR-Scan-Option.
  - **`clue/`**: Die Bildschirme zur Anzeige der Hinweis-Details und der Liste der gefundenen Hinweise.
  - **`admin/`**: Alle Bildschirme für den passwortgeschützten Verwaltungsbereich.
  - **`shared/`**: Wiederverwendbare Widgets, wie z.B. der `qr_scanner_screen`.

- **`assets/hunts.json`**: Die "Datenbank" der App. Diese JSON-Datei enthält die Start-Hinweise und dient als Vorlage, die beim ersten App-Start in den beschreibbaren Speicher des Geräts kopiert wird.

## 🚀 Setup

1. **Flutter Installieren**: Stellen Sie sicher, dass Sie [Flutter](https://flutter.dev/docs/get-started/install) auf Ihrem System installiert haben.
2. **Abhängigkeiten installieren**: Führen Sie `flutter pub get` im Stammverzeichnis des Projekts aus.
3. **App ausführen**: Führen Sie `flutter run` aus, um die App auf einem Emulator oder einem physischen Gerät zu starten.

## 💡 Zukünftige Ideen

Das Projekt hat eine solide Grundlage und kann leicht um weitere spannende Features erweitert werden:

- **Story & Theming**: Gib deiner Schnitzeljagd ein Thema (z.B. Piraten, Agenten) und passe das Design der App entsprechend an.
- **Mehrspieler-Modus**: Ermöglichen Sie es mehreren Teams, gegeneinander anzutreten.
- **Erweiterte Rätseltypen**: Fügen Sie neue Rätseltypen wie Puzzles, Schieberätsel oder Wortspiele hinzu.
- **Web-Version**: Erstellen Sie eine Web-Version des Admin-Bereichs für eine einfachere Verwaltung am Desktop.
- **Lokalisierung**: Übersetzen Sie die App in weitere Sprachen.