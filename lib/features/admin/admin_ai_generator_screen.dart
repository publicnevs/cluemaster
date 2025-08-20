// lib/features/admin/admin_ai_generator_screen.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../core/services/clue_service.dart';
import '../../data/models/hunt.dart';
import '../../core/services/api_keys.dart';

class AdminAiGeneratorScreen extends StatefulWidget {
  const AdminAiGeneratorScreen({super.key});

  @override
  State<AdminAiGeneratorScreen> createState() => _AdminAiGeneratorScreenState();
}

class _AdminAiGeneratorScreenState extends State<AdminAiGeneratorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _clueService = ClueService();

  // Controller für die Felder
  final _themaController = TextEditingController();
  final _zielController = TextEditingController();
  final _elementeController = TextEditingController();
  String _selectedStimmung = 'Spannend';
  double _stationenAnzahl = 5;
  String _selectedAgeGroup = 'Jugendliche (10-14)';

  bool _isLoading = false;
  String? _errorMessage;

  final List<String> _stimmungen = ['Spannend', 'Humorvoll', 'Mysteriös', 'Action-geladen', 'Märchenhaft', 'Gruselig', 'Sci-Fi'];
  final List<String> _ageGroups = ['Kinder (6-9)', 'Jugendliche (10-14)', 'Erwachsene (15+)'];

  Future<void> _executeGeneration(String prompt) async {
    if (geminiApiKey == "DEIN_GEMINI_API_KEY" || geminiApiKey.isEmpty) {
      setState(() => _errorMessage = 'Bitte füge deinen Gemini API Key in die Datei "lib/core/services/api_keys.dart" ein.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final model = GenerativeModel(model: 'gemini-1.5-flash-latest', apiKey: geminiApiKey);
      final response = await model.generateContent([Content.text(prompt)]);

      if (response.text == null) {
        throw Exception('Die KI hat keine gültige Antwort geliefert.');
      }

      String jsonString = response.text!.replaceAll('```json', '').replaceAll('```', '').trim();
      final jsonResponse = jsonDecode(jsonString);
      final generatedHunt = Hunt.fromJson(jsonResponse);

      final allHunts = await _clueService.loadHunts();
      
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
      await _clueService.saveHunts(allHunts);

      if (mounted) {
        Navigator.pop(context, true);
      }

    } catch (e) {
      setState(() {
        _errorMessage = 'Fehler bei der Generierung: ${e.toString()}\n\nPrüfe die Server-Antwort im Debug-Log. Möglicherweise war das JSON fehlerhaft.';
        debugPrint("Fehlerhafte KI-Antwort:\n${e.toString()}");
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _generateMission() async {
    if (!_formKey.currentState!.validate()) return;
    final prompt = _buildFullPrompt();
    await _executeGeneration(prompt);
  }

  Future<void> _generateSurpriseMission() async {
    final prompt = _buildSurprisePrompt();
    await _executeGeneration(prompt);
  }

  // GEÄNDERT: Prompt mit neuen, strikten Regeln für Antwort und Hinweise
  String _buildFullPrompt() {
    final thema = _themaController.text.trim();
    final ziel = _zielController.text.trim();
    final elemente = _elementeController.text.trim();
    final anzahl = _stationenAnzahl.toInt();
    final alter = _selectedAgeGroup;

    return """
    **ROLLE & ZIEL:**
    Du bist ein preisgekrönter Gamedesigner und Storyteller, spezialisiert auf fesselnde, interaktive Abenteuer für eine Schnitzeljagd-App.
    Deine Aufgabe ist es, eine komplette, logisch konsistente und spielbare Mission im JSON-Format zu erstellen, basierend auf den Vorgaben des Nutzers.

    **NUTZERVORGABEN:**
    - Thema: "$thema"
    - Stimmung/Flavor: "$_selectedStimmung"
    - Ziel der Mission: "$ziel"
    - Besondere Elemente: "$elemente"
    - Ungefähre Anzahl der Stationen: "$anzahl"
    - Zielgruppe/Alter: "$alter"

    **KREATIVE LEITPLANKEN (SEHR WICHTIG):**
    1.  **Tiefe Story:** Erschaffe eine fesselnde Geschichte mit einem klaren roten Faden und unerwarteten Wendungen.
    2.  **Abwechslungsreiche & Altersgerechte Rätsel:** Die Rätsel MÜSSEN zur Zielgruppe "$alter" passen. Mische verschiedene Typen:
        - Mindestens ein `riddleType: "MULTIPLE_CHOICE"`.
        - Mindestens ein `textEffect: "REVERSE"` bei einer text-basierten Station.
        - Baue mindestens eine bedeutungsvolle Entscheidung (`riddleType: "DECISION"`) ein, die zu unterschiedlichen Story-Pfaden führt.

    **TECHNISCHE ANFORDERUNGEN & REGELN (EXAKT EINZUHALTEN):**
    1.  **NUR JSON:** Deine Antwort darf AUSSCHLIESSLICH das valide JSON-Objekt enthalten.
    2.  **Stations-Schlüssel:** Die Schlüssel in der `clues`-Map müssen einzigartige, einzelne Wörter in GROSSBUCHSTABEN sein.
    3.  **Start & Ende:** Die erste Station MUSS den Schlüssel "STARTX" haben. Die letzte(n) Station(en) MÜSSEN `isFinalClue: true` haben und dürfen KEINEN `nextClueCode` enthalten.
    4.  **Verknüpfungen:** Alle `nextClueCode` und `decisionNextClueCodes` MÜSSEN auf existierende Schlüssel verweisen.
    5.  **Text-Rätsel-Antworten:** Für jedes Rätsel mit `riddleType: "TEXT"` MUSS der Wert im Feld `answer` ein **einzelnes Wort ohne Leerzeichen** sein.
    6.  **Hinweis-System (KRITISCH):** JEDES Rätsel (jede Station mit `question`, außer `DECISION`) MUSS exakt ZWEI Hinweise haben:
        - `hint1`: Ein kreativer Tipp, der den Spieler in die richtige Richtung lenkt.
        - `hint2`: Die **exakte und direkte Lösung**. Der Wert von `hint2` MUSS identisch mit dem Wert im `answer`-Feld sein.

    **BEISPIEL FÜR KORREKTES RÄTSEL:**
    "RAETSEL_BEISPIEL": {
        "question": "Welches Tier miaut?",
        "answer": "KATZE",
        "hint1": "Es ist ein beliebtes Haustier, das gerne schläft.",
        "hint2": "KATZE",
        "riddleType": "TEXT",
        "nextClueCode": "..."
    }

    **FINALE ANWEISUNG:**
    Erstelle jetzt das JSON für die spezifizierte Mission. Überprüfe deine Ausgabe sorgfältig auf JSON-Validität und die Einhaltung ALLER Regeln, bevor du sie generierst.
    """;
  }

  // GEÄNDERT: "Überrasch mich"-Prompt ebenfalls mit den neuen Regeln
  String _buildSurprisePrompt() {
    final anzahl = _stationenAnzahl.toInt();
    final alter = _selectedAgeGroup;

    return """
    **ROLLE & ZIEL:**
    Du bist ein preisgekrönter Gamedesigner mit grenzenloser Fantasie.
    Deine Aufgabe ist es, dir eine komplett neue, originelle und spielbare Mission für eine Schnitzeljagd-App auszudenken und sie als valides JSON-Objekt auszugeben.

    **RAHMENBEDINGUNGEN:**
    - Ungefähre Anzahl der Stationen: "$anzahl"
    - Zielgruppe/Alter: "$alter"

    **KREATIVE ANFORDERUNGEN:**
    1.  **Originelles Thema & Story:** Erfinde ein einzigartiges Thema und eine fesselnde Geschichte.
    2.  **Abwechslungsreiche & Altersgerechte Rätsel:** Die Rätsel MÜSSEN zur Zielgruppe "$alter" passen. Mische verschiedene Typen, darunter `MULTIPLE_CHOICE`, `DECISION` und `TEXT` mit `textEffect`.

    **TECHNISCHE ANFORDERUNGEN & REGELN (EXAKT EINZUHALTEN):**
    1.  **NUR JSON:** Deine Antwort darf AUSSCHLIESSLICH das valide JSON-Objekt enthalten.
    2.  **Stations-Schlüssel:** Die Schlüssel in der `clues`-Map müssen einzigartige, einzelne Wörter in GROSSBUCHSTABEN sein.
    3.  **Start & Ende:** Die erste Station MUSS den Schlüssel "STARTX" haben. Die letzte(n) Station(en) MÜSSEN `isFinalClue: true` haben und dürfen KEINEN `nextClueCode` enthalten.
    4.  **Verknüpfungen:** Alle `nextClueCode` und `decisionNextClueCodes` MÜSSEN auf existierende Schlüssel verweisen.
    5.  **Text-Rätsel-Antworten:** Für jedes Rätsel mit `riddleType: "TEXT"` MUSS der Wert im Feld `answer` ein **einzelnes Wort ohne Leerzeichen** sein.
    6.  **Hinweis-System (KRITISCH):** JEDES Rätsel (jede Station mit `question`, außer `DECISION`) MUSS exakt ZWEI Hinweise haben:
        - `hint1`: Ein kreativer Tipp, der den Spieler in die richtige Richtung lenkt.
        - `hint2`: Die **exakte und direkte Lösung**. Der Wert von `hint2` MUSS identisch mit dem Wert im `answer`-Feld sein.
    7.  **Name & Briefing:** Erfinde einen packenden `name` und einen kurzen, neugierig machenden `briefingText` für die Mission.

    **FINALE ANWEISUNG:**
    Überrasche mich! Erstelle jetzt das JSON für eine einzigartige Mission. Überprüfe deine Ausgabe sorgfältig auf JSON-Validität und die Einhaltung ALLER Regeln.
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
          padding: const EdgeInsets.all(16.0),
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
              max: 15,
              divisions: 12,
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
              Column(
                children: [
                  ElevatedButton.icon(
                    onPressed: _generateMission,
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('Mission generieren'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _generateSurpriseMission,
                    icon: const Icon(Icons.casino_outlined),
                    label: const Text('Überrasch mich!'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      foregroundColor: Colors.amber,
                      side: const BorderSide(color: Colors.amber),
                    ),
                  ),
                ],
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

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }
}