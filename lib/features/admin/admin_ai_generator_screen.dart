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

  // Controller für die neuen Felder
  final _themaController = TextEditingController();
  final _zielController = TextEditingController();
  final _elementeController = TextEditingController();
  String _selectedStimmung = 'Spannend';
  double _stationenAnzahl = 5;

  bool _isLoading = false;
  String? _errorMessage;

  final List<String> _stimmungen = ['Spannend', 'Humorvoll', 'Mysteriös', 'Action-geladen', 'Märchenhaft', 'Gruselig'];

  Future<void> _generateMission() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (geminiApiKey == "DEIN_GEMINI_API_KEY" || geminiApiKey.isEmpty) {
      setState(() => _errorMessage = 'Bitte füge deinen Gemini API Key in die Datei "lib/core/services/api_keys.dart" ein.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // KORREKTUR: Modellname auf eine aktuelle Version geändert
      final model = GenerativeModel(model: 'gemini-1.5-flash-latest', apiKey: geminiApiKey);
      final fullPrompt = _buildFullPrompt();
      final response = await model.generateContent([Content.text(fullPrompt)]);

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
        _errorMessage = 'Fehler bei der Generierung: ${e.toString()}';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _buildFullPrompt() {
    final thema = _themaController.text.trim();
    final ziel = _zielController.text.trim();
    final elemente = _elementeController.text.trim();
    final anzahl = _stationenAnzahl.toInt();

    return """
    Du bist ein kreativer Autor für Text-Adventures und Schnitzeljagden.
    Deine Aufgabe ist es, basierend auf den folgenden Spezifikationen eine vollständige, spielbare Mission zu erstellen.
    Das Ergebnis MUSS ein einziges, valides JSON-Objekt sein, das exakt der unten definierten Struktur folgt.
    Gib KEINEN Text, keine Erklärungen oder Markdown-Formatierungen außerhalb des JSON-Objekts aus.

    **MISSIONS-SPEZIFIKATIONEN:**
    - Thema: "$thema"
    - Stimmung/Flavor: "$_selectedStimmung"
    - Ziel der Mission: "$ziel"
    - Besondere Elemente, die vorkommen sollen: "$elemente"
    - Ungefähre Anzahl der Stationen: "$anzahl"

    **ANFORDERUNGEN AN DIE MISSION:**
    1. Erfinde einen passenden `name` und einen atmosphärischen `briefingText`.
    2. Erstelle eine `clues`-Map mit ca. $anzahl Stationen.
    3. Die erste Station MUSS den Schlüssel "START" haben.
    4. Jede Station muss einen einzigartigen, thematisch passenden Schlüssel haben (z.B. "ALTE_BRUECKE", "GEHEIMTRESOR").
    5. Verknüpfe die Stationen logisch über das `nextClueCode`-Feld.
    6. Die letzte Station muss `isFinalClue` auf `true` gesetzt haben und keinen `nextClueCode`.
    7. Baue mindestens ein oder zwei Rätsel ein (`question` und `answer`). Setze dafür `riddleType` auf "TEXT" oder "MULTIPLE_CHOICE".
    8. Alle Stationen sind vom Typ "text" und haben einen `content` und eine `description`.

    **JSON-STRUKTUR:**
    {
      "name": "String",
      "briefingText": "String",
      "clues": {
        "START": {
          "type": "text",
          "content": "String - Die Geschichte oder der Hinweis.",
          "description": "String - Eine kurze Ortsbeschreibung oder ein Titel.",
          "nextClueCode": "SCHLUESSEL_ZUM_NAECHSTEN_RAUM",
          "isFinalClue": false
        },
        "WEITERE_STATION": {
          "type": "text",
          "content": "String",
          "description": "String",
          "question": "String (optional)",
          "answer": "String (optional)",
          "options": ["Option A", "Option B", "Option C"],
          "riddleType": "MULTIPLE_CHOICE",
          "nextClueCode": "...",
          "isFinalClue": false
        }
      }
    }

    Erstelle jetzt das JSON für die spezifizierte Mission.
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
              max: 10,
              divisions: 7,
              label: _stationenAnzahl.round().toString(),
              onChanged: (double value) {
                setState(() => _stationenAnzahl = value);
              },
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
                  padding: const EdgeInsets.symmetric(vertical: 16),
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

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }
}
