// lib/features/admin/admin_ai_generator_screen.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../core/services/ai_service.dart';
import '../../data/models/hunt.dart';
import '../../core/services/api_keys.dart';
import '../../data/repositories/hunt_repository.dart';

/// Ein Bildschirm, der es Administratoren ermöglicht, eine neue Schnitzeljagd
/// mithilfe einer KI zu generieren.
///
/// Der Benutzer gibt verschiedene Parameter wie Thema, Stimmung und Zielgruppe an,
/// die dann zu einem detaillierten Prompt für das KI-Modell zusammengesetzt werden.
class AdminAiGeneratorScreen extends StatefulWidget {
  /// Erstellt eine Instanz von [AdminAiGeneratorScreen].
  const AdminAiGeneratorScreen({super.key});

  @override
  State<AdminAiGeneratorScreen> createState() => _AdminAiGeneratorScreenState();
}

class _AdminAiGeneratorScreenState extends State<AdminAiGeneratorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _aiService = AiService();
  final _huntRepository = HuntRepository();

  // Controller für die Formularfelder
  final _themaController = TextEditingController();
  final _zielController = TextEditingController();
  final _elementeController = TextEditingController();
  String _selectedStimmung = 'Spannend';
  double _stationenAnzahl = 5;
  String _selectedAgeGroup = 'Jugendliche (10-14)';

  bool _isLoading = false;
  String? _errorMessage;

  final List<String> _stimmungen = ['Spannend', 'Humorvoll', 'Mysteriös', 'Action-geladen', 'Märchenhaft', 'Gruselig'];
  final List<String> _ageGroups = ['Kinder (6-9)', 'Jugendliche (10-14)', 'Erwachsene (15+)'];

  /// Startet den Prozess zur Generierung der Mission.
  ///
  /// Validiert das Formular, baut den Prompt zusammen, ruft den [AiService] auf,
  /// verarbeitet die JSON-Antwort und speichert die neue Jagd.
  Future<void> _generateMission() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (geminiApiKey.isEmpty) {
      setState(() => _errorMessage = 'Bitte füge deinen Gemini API Key in die Datei ".env" ein.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final fullPrompt = _buildFullPrompt();
      final responseText = await _aiService.generateMissionWithAi(fullPrompt);

      if (responseText == null) {
        throw Exception('Die KI hat keine gültige Antwort geliefert.');
      }

      // Extrahiert das JSON-Objekt robust aus der KI-Antwort.
      final startIndex = responseText.indexOf('{');
      final endIndex = responseText.lastIndexOf('}');
      if (startIndex == -1 || endIndex == -1) {
        throw Exception('Antwort enthielt kein valides JSON-Objekt.');
      }
      final jsonString = responseText.substring(startIndex, endIndex + 1);
      
      final jsonResponse = jsonDecode(jsonString);
      final generatedHunt = Hunt.fromJson(jsonResponse);

      final allHunts = await _huntRepository.loadHunts();
      
      // Stellt sicher, dass der Name der neuen Jagd eindeutig ist.
      String finalName = generatedHunt.name;
      int counter = 1;
      while (allHunts.any((h) => h.name.toLowerCase() == finalName.toLowerCase())) {
        finalName = '${generatedHunt.name} ($counter)';
        counter++;
      }
      
      final huntToSave = Hunt(
        name: finalName,
        briefingText: generatedHunt.briefingText,
        clues: generatedHunt.clues,
        items: {},
        startingItemIds: [],
        geofenceTriggers: [],
        clueOrder: [],
      );

      allHunts.add(huntToSave);
      await _huntRepository.saveHunts(allHunts);

      if (mounted) {
        Navigator.pop(context, true);
      }

    } catch (e) {
      setState(() {
        _errorMessage = 'Fehler bei der Generierung: ${e.toString()}';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Baut den vollständigen System- und Benutzer-Prompt für die KI zusammen.
  ///
  /// Kombiniert die Benutzereingaben mit festen Anweisungen zur Struktur
  /// und zum Format der erwarteten JSON-Antwort.
  String _buildFullPrompt() {
    final thema = _themaController.text.trim();
    final ziel = _zielController.text.trim();
    final elemente = _elementeController.text.trim();
    final anzahl = _stationenAnzahl.toInt();
    final alter = _selectedAgeGroup;

    return """
    **ROLLE & ZIEL:**
    Du bist ein preisgekrönter Gamedesigner und Storyteller, spezialisiert auf fesselnde Text-Adventures.
    Deine Aufgabe ist es, eine komplette, logisch konsistente und spielbare Mission im JSON-Format zu erstellen, basierend auf den Vorgaben des Nutzers.

    **NUTZERVORGABEN:**
    - Thema: "$thema"
    - Stimmung/Flavor: "$_selectedStimmung"
    - Ziel der Mission: "$ziel"
    - Besondere Elemente: "$elemente"
    - Ungefähre Anzahl der Stationen: "$anzahl"
    - Zielgruppe/Alter: "$alter"

    **KREATIVE LEITPLANKEN:**
    1.  **Roter Faden:** Die Geschichte muss einen klaren Anfang, eine Mitte und ein Ende haben. Jede Station soll die Handlung logisch vorantreiben.
    2.  **Atmosphäre:** Die Texte in `description` sollen die Atmosphäre des Ortes beschreiben. Die Texte in `content` sollen die Handlung erzählen oder den nächsten Hinweis geben.
    3.  **Lösbare Rätsel:** Die Rätsel (`question` und `answer`) müssen thematisch zur Mission passen und für die Zielgruppe "$alter" lösbar sein. Mische Beobachtungsaufgaben mit einfachen Logikrätseln.
    4.  **Hinweise:** JEDES Rätsel (jede Station mit einem `question`) MUSS einen hilfreichen `hint1` UND zur Lösung den 'hint2' bekommen.
    5.  **Entscheidungen:** Baue mindestens eine Station mit `riddleType: "DECISION"` ein, die eine Verzweigung in der Geschichte ermöglicht.

    **TECHNISCHE ANFORDERUNGEN (SEHR WICHTIG):**
    1.  **NUR JSON:** Deine Antwort darf AUSSCHLIESSLICH das valide JSON-Objekt enthalten. Kein einleitender Text, keine Kommentare, keine Markdown-Formatierung.
    2.  **Stations-Schlüssel:** Die Schlüssel in der `clues`-Map müssen einzigartige, einzelne Wörter sein, in GROSSBUCHSTABEN, und idealerweise um die 6 Buchstaben lang (z.B. "KRYPTA", "FUNKTURM", "ARCHIV").
    3.  **Erste Station:** Die erste Station MUSS den Schlüssel "STARTX" haben.
    4.  **Verknüpfungen:** Der Wert von `nextClueCode` und `decisionNextClueCodes` muss IMMER auf einen anderen, existierenden Schlüssel in der `clues`-Map verweisen.
    5.  **Letzte Station:** Die letzte Station muss `isFinalClue: true` haben und darf KEINEN `nextClueCode` enthalten.

    **EXAKTE JSON-STRUKTUR (Beispiel mit allen Feldern):**
    {
      "name": "String",
      "briefingText": "String",
      "clues": {
        "START": {
          "type": "text",
          "content": "String",
          "description": "String",//
          "nextClueCode": "NAECHSTE_STATION",
          "isFinalClue": false
        },
        "RAETSEL_STATION": {
          "type": "text",
          "content": "String",
          "description": "String",
          "question": "String",
          "answer": "String",
          "hint1": "String",
          "riddleType": "TEXT",
          "nextClueCode": "...",
          "isFinalClue": false
        },
        "ENTSCHEIDUNG": {
            "type": "text",
            "content": "Du stehst vor einer Weggabelung.",
            "description": "Ein alter Pfad",
            "question": "Welchen Weg wählst du?",
            "riddleType": "DECISION",
            "options": ["Den linken Pfad", "Den rechten Pfad"],
            "decisionNextClueCodes": ["PFAD_LINKS", "PFAD_RECHTS"],
            "isFinalClue": false
        }
      }
    }

    **FINALE ANWEISUNG:**
    Erstelle jetzt das JSON für die spezifizierte Mission. Überprüfe deine Ausgabe sorgfältig auf JSON-Validität und die Einhaltung aller Regeln, bevor du sie generierst.
    """;
  }

  @override
  void dispose() {
    _themaController.dispose();
    _zielController.dispose();
    _elementeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KI-Spieldesigner'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 16.0),
          children: [
            _buildSectionHeader('1. Was ist das Thema?'),
            TextFormField(
              controller: _themaController,
              decoration: const InputDecoration(
                hintText: 'z.B. Ein Piratenabenteuer auf einer tropischen Insel',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.isEmpty) ? 'Bitte ein Thema angeben.' : null,
            ),
            
            const SizedBox(height: 24),
            _buildSectionHeader('2. Welche Stimmung soll die Mission haben?'),
            Wrap(
              spacing: 8.0,
              children: _stimmungen.map((stimmung) {
                return ChoiceChip(
                  label: Text(stimmung),
                  selected: _selectedStimmung == stimmung,
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedStimmung = stimmung);
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 24),
            _buildSectionHeader('3. Was ist das Ziel der Mission?'),
            TextFormField(
              controller: _zielController,
              decoration: const InputDecoration(
                hintText: 'z.B. Den versteckten Schatz des Kapitäns finden',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.isEmpty) ? 'Bitte ein Ziel angeben.' : null,
            ),

            const SizedBox(height: 24),
            _buildSectionHeader('4. Besondere Elemente (optional)'),
            TextFormField(
              controller: _elementeController,
              decoration: const InputDecoration(
                hintText: 'z.B. Ein sprechender Papagei, eine mysteriöse Karte',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 24),
            _buildSectionHeader('5. Ungefähre Anzahl der Stationen'),
            Slider(
              value: _stationenAnzahl,
              min: 3,
              max: 10,
              divisions: 7,
              label: _stationenAnzahl.round().toString(),
              onChanged: (double value) {
                setState(() => _stationenAnzahl = value);
              },
            ),

            const SizedBox(height: 24),
            _buildSectionHeader('6. Für welches Alter ist die Mission?'),
            Wrap(
              spacing: 8.0,
              children: _ageGroups.map((age) {
                return ChoiceChip(
                  label: Text(age),
                  selected: _selectedAgeGroup == age,
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedAgeGroup = age);
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 32),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else
              ElevatedButton.icon(
                onPressed: _generateMission,
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Mission generieren'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.redAccent),
                textAlign: TextAlign.center,
              ),
            ]
          ],
        ),
      ),
    );
  }

  /// Ein Hilfs-Widget zum Erstellen einer Sektionsüberschrift.
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }
}