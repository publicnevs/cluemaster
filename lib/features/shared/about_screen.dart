// lib/features/shared/about_screen.dart

import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Über diese App'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Center(
            child: Column(
              children: [
                Text(
                  'MissionControl',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'SpecialElite',
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Version 1.0.0',
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                ),
                SizedBox(height: 24),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    'Eine interaktive Schnitzeljagd-Plattform, entwickelt für Abenteuer und Rätselspaß.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 48),

          // --- Feature Liste ---
          _FeatureSection(
            title: 'App-Struktur & Allgemein',
            features: const [
              'Cross-Plattform: Entwickelt mit Flutter für Android & iOS.',
              'Offline-Fähigkeit: Vollständig ohne Internetverbindung spielbar.',
              'Lokale Speicherung: Alle Missionen und Spielstände werden als JSON-Dateien auf dem Gerät gespeichert.',
              'Sound-Engine: Dedizierter Service für kontextbezogene Soundeffekte (Erfolg, Fehler, Klick etc.).',
              'Haptisches Feedback: Nutzung des Vibrationsmotors für wichtige Interaktionen.',
              'Theming-Engine: Missionen können mit einer eigenen Primärfarbe und Schriftart gestaltet werden.',
              'Splash Screen: Atmosphärischer Startbildschirm je Mission, anpassbar.',
            ],
          ),
          _FeatureSection(
            title: 'Features für Spieler',
            children: [
              _FeatureSubSection(
                title: 'Missions-Handling',
                features: const [
                  'Missionsauswahl: Übersichtlicher Startbildschirm mit allen verfügbaren Missionen.',
                  'Spielstand-Management: Option, eine begonnene Mission fortzusetzen oder komplett neu zu starten.',
                  'Missions-Briefing: Immersiver Einführungsbildschirm mit Story und Bild vor Missionsstart.',
                  'Fortschritts-Logbuch: Alle besuchten Stationen werden in einer Liste gespeichert und können erneut aufgerufen werden.',
                  'Game-Header (HUD): Ständige Anzeige von Missions-Namen, Timer, Stations-Fortschritt und Schnellzugriff auf Inventar & Menü.',
                ],
              ),
              _FeatureSubSection(
                title: 'Gameplay & Interaktion',
                features: const [
                  'Code-Eingabe: Zentrales Eingabefeld für 6-stellige alphanumerische Codes.',
                  'QR-Code-Scanner: Integrierte Funktion zum Scannen von QR-Codes als Alternative zur manuellen Eingabe.',
                  'Automatische Code-Eingabe: Nach dem Lösen bestimmter Rätsel kann der nächste Code animiert und automatisch eingegeben werden.',
                ],
              ),
              _FeatureSubSection(
                title: 'Stations-Inhalte & Effekte',
                features: const [
                  'Multimedia-Hinweise: Text (Markdown), Bild, Audio, Video.',
                  'Kryptische Texteffekte: Morsecode (mit Ton), Rückwärts, Ohne Vokale, Spiegel-Wörter.',
                  'Interaktive Bildeffekte: Puzzle, Farben invertieren, Schwarz-Weiß.',
                ],
              ),
              _FeatureSubSection(
                title: 'Rätseltypen & Herausforderungen',
                features: const [
                  'Text-Rätsel: Klassische Frage mit einer Texteingabe als Antwort.',
                  'Multiple-Choice-Rätsel: Frage mit bis zu vier vorgegebenen Antwortmöglichkeiten.',
                  'GPS-Rätsel: Spieler muss einen realen Ort finden, mit Kompass und Live-Distanzanzeige.',
                  'Muster-Rätsel: Spieler muss auf einem 3x3-Gitter ein Muster korrekt nachzeichnen.',
                  'Entscheidungs-Rätsel: Ermöglicht Story-Verzweigungen durch Auswahl aus mehreren Wegen.',
                  'Gestaffeltes Hilfesystem: Nach 2 und 4 Fehlversuchen können optional Hilfetexte angefordert werden.',
                ],
              ),
              _FeatureSubSection(
                title: 'Inventar & Werkzeuge ("Rucksack")',
                features: const [
                  'Gegenstände sammeln: Spieler erhalten Items als Belohnung für Rätsel oder durch Geofences.',
                  'Inventar-Ansicht: Alle gesammelten Gegenstände werden im "Rucksack" angezeigt.',
                  'Bedingungs-Items: Bestimmte Stationen können den Besitz eines Items voraussetzen.',
                  'Globale Werkzeuge: Taschenlampe, Caesar-Verschlüsselung, Morse-Alphabet.',
                ],
              ),
              _FeatureSubSection(
                title: 'Spielabschluss',
                features: const [
                  'Erfolgsbildschirm: Spezieller Bildschirm nach Abschluss der finalen Station mit Konfetti-Effekt.',
                  'Detaillierte Auswertung: Anzeige von benötigter Zeit, Fehlversuchen, genutzten Hinweisen und Gesamt-Score.',
                  '"Hall of Fame": Eine persistente Statistik-Seite, die die Bestleistungen für alle abgeschlossenen Missionen anzeigt.',
                ],
              ),
            ],
          ),
          _FeatureSection(
            title: 'Features für Administratoren',
            children: [
              _FeatureSubSection(
                title: 'Sicherheit & Zugang',
                features: const [
                  'Passwortgeschützter Bereich: Sicherer Zugang zum gesamten Editor.',
                  'Biometrischer Login: Login per Fingerabdruck oder Gesichtserkennung.',
                  'Passwort-Management: Das Admin-Passwort kann geändert werden.',
                  'Backup-Passwort: Tägliches, dynamisches Notfall-Passwort.',
                ],
              ),
              _FeatureSubSection(
                title: 'Missions-Management',
                features: const [
                  'CRUD-Operationen: Missionen können direkt in der App erstellt, bearbeitet und gelöscht werden.',
                  'Import / Export: Missionen können als .cluemaster-Datei (inkl. aller Medien) exportiert und geteilt werden.',
                  'KI-Missions-Generator: Nutzt die Gemini API zur Erstellung von Spielinhalten auf Basis von Stichworten.',
                ],
              ),
              _FeatureSubSection(
                title: 'Stations-Editor ("Mission Planner")',
                features: const [
                  'Visueller Flow-Chart: Grafische Oberfläche zur Visualisierung der Stations-Verknüpfungen.',
                  'Flow-Analyse: Erkennt automatisch logische Fehler wie Sackgassen, unerreichbare Stationen oder Zyklen.',
                  'Umfassender Stations-Editor: Freie Wahl des Medientyps, direkter Medien-Upload, Konfiguration aller Rätseltypen etc.',
                  'Stationen können einfach dupliziert werden.',
                ],
              ),
              _FeatureSubSection(
                title: 'Item- & Geofence-Management',
                features: const [
                  'Item-Editor: Erstellen und Verwalten von missions-spezifischen Gegenständen.',
                  'Globale Werkzeugkiste: Editor zum Hinzufügen von globalen, wiederverwendbaren Werkzeugen.',
                  'Start-Ausrüstung: Festlegen, welche Items ein Spieler zu Beginn einer Mission besitzt.',
                  'Geofence-Editor: Erstellen und Verwalten von ortsbasierten Auslösern (GPS-Zonen).',
                ],
              ),
            ],
          ),
          
          const SizedBox(height: 40),
          const Center(
            child: Text(
              '(C) 2025 by Sven Kompe',
              style: TextStyle(fontSize: 14, color: Colors.white54),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _FeatureSection extends StatelessWidget {
  final String title;
  final List<String>? features;
  final List<Widget>? children;

  const _FeatureSection({
    required this.title,
    this.features,
    this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ExpansionTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: children ?? (features?.map((text) => _FeatureText(text)).toList() ?? []),
      ),
    );
  }
}

class _FeatureSubSection extends StatelessWidget {
  final String title;
  final List<String> features;

  const _FeatureSubSection({required this.title, required this.features});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
          const SizedBox(height: 4),
          ...features.map((text) => _FeatureText(text)),
        ],
      ),
    );
  }
}


class _FeatureText extends StatelessWidget {
  final String text;
  const _FeatureText(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(fontSize: 12, color: Colors.white54)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12, color: Colors.white70, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
