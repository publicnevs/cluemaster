// lib/features/admin/widgets/clue_riddle_section.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../data/models/clue.dart';
import '../../../data/models/item.dart';

class ClueRiddleSection extends StatefulWidget {
  final Clue initialClue;
  final List<Item> availableItems;
  final bool isFetchingLocation;
  final VoidCallback onPickLocationOnMap;
  final VoidCallback onGetCurrentLocation;
  final VoidCallback onPickGpsBackgroundImage;

  const ClueRiddleSection({
    super.key,
    required this.initialClue,
    required this.availableItems,
    required this.isFetchingLocation,
    required this.onPickLocationOnMap,
    required this.onGetCurrentLocation,
    required this.onPickGpsBackgroundImage,
  });

  @override
  State<ClueRiddleSection> createState() => ClueRiddleSectionState();
}

class ClueRiddleSectionState extends State<ClueRiddleSection> {
  // Eigene Controller und State-Variablen
  late TextEditingController _questionController;
  late TextEditingController _answerController;
  late TextEditingController _patternAnswerController;
  late TextEditingController _hint1Controller;
  late TextEditingController _hint2Controller;
  late TextEditingController _option1Controller;
  late TextEditingController _option2Controller;
  late TextEditingController _option3Controller;
  late TextEditingController _option4Controller;
  late TextEditingController _decisionCode1Controller;
  late TextEditingController _decisionCode2Controller;
  late TextEditingController _decisionCode3Controller;
  late TextEditingController _decisionCode4Controller;
  late TextEditingController _rewardTextController;
  
  // KORREKTUR: Diese Controller müssen öffentlich sein
  late TextEditingController latitudeController;
  late TextEditingController longitudeController;
  late TextEditingController radiusController;

  late RiddleType _riddleType;
  late String? _backgroundImagePath;
  late String? _selectedRewardItemId;
  late List<PathStep> _pathSteps;
  late bool _isRiddle;

  @override
  void initState() {
    super.initState();
    final clue = widget.initialClue;
    _isRiddle = clue.isRiddle;
    _questionController = TextEditingController(text: clue.question ?? '');
    _answerController = TextEditingController(text: clue.answer ?? '');
    _patternAnswerController = TextEditingController(text: clue.patternAnswer ?? '');
    _hint1Controller = TextEditingController(text: clue.hint1 ?? '');
    _hint2Controller = TextEditingController(text: clue.hint2 ?? '');
    _rewardTextController = TextEditingController(text: clue.rewardText ?? '');
    _riddleType = clue.riddleType;
    _backgroundImagePath = clue.backgroundImagePath;
    _selectedRewardItemId = clue.rewardItemId;
    _pathSteps = List<PathStep>.from(clue.pathSteps);
    
    // KORREKTUR: Zuweisung zu den öffentlichen Controllern
    latitudeController = TextEditingController(text: clue.latitude?.toString() ?? '');
    longitudeController = TextEditingController(text: clue.longitude?.toString() ?? '');
    radiusController = TextEditingController(text: clue.radius?.toString() ?? '20');

    _option1Controller = TextEditingController(text: (clue.options?.isNotEmpty ?? false) ? clue.options![0] : '');
    _option2Controller = TextEditingController(text: (clue.options?.length ?? 0) > 1 ? clue.options![1] : '');
    _option3Controller = TextEditingController(text: (clue.options?.length ?? 0) > 2 ? clue.options![2] : '');
    _option4Controller = TextEditingController(text: (clue.options?.length ?? 0) > 3 ? clue.options![3] : '');
    
    _decisionCode1Controller = TextEditingController(text: (clue.decisionNextClueCodes?.isNotEmpty ?? false) ? clue.decisionNextClueCodes![0] : '');
    _decisionCode2Controller = TextEditingController(text: (clue.decisionNextClueCodes?.length ?? 0) > 1 ? clue.decisionNextClueCodes![1] : '');
    _decisionCode3Controller = TextEditingController(text: (clue.decisionNextClueCodes?.length ?? 0) > 2 ? clue.decisionNextClueCodes![2] : '');
    _decisionCode4Controller = TextEditingController(text: (clue.decisionNextClueCodes?.length ?? 0) > 3 ? clue.decisionNextClueCodes![3] : '');
  }
  
  @override
  void dispose() {
    // Alle Controller aufräumen
    _questionController.dispose();
    _answerController.dispose();
    _patternAnswerController.dispose();
    _hint1Controller.dispose();
    _hint2Controller.dispose();
    _option1Controller.dispose();
    _option2Controller.dispose();
    _option3Controller.dispose();
    _option4Controller.dispose();
    _decisionCode1Controller.dispose();
    _decisionCode2Controller.dispose();
    _decisionCode3Controller.dispose();
    _decisionCode4Controller.dispose();
    // KORREKTUR: Öffentliche Controller auch aufräumen
    latitudeController.dispose();
    longitudeController.dispose();
    radiusController.dispose();
    _rewardTextController.dispose();
    super.dispose();
  }

  Map<String, dynamic> getUpdatedData() {
    final options = [
      _option1Controller.text.trim(),
      _option2Controller.text.trim(),
      _option3Controller.text.trim(),
      _option4Controller.text.trim()
    ].where((o) => o.isNotEmpty).toList();

    final decisionCodes = [
      _decisionCode1Controller.text.trim(),
      _decisionCode2Controller.text.trim(),
      _decisionCode3Controller.text.trim(),
      _decisionCode4Controller.text.trim()
    ].sublist(0, options.length);

    return {
      'isRiddle': _isRiddle,
      'question': _isRiddle ? _questionController.text.trim() : null,
      'riddleType': _isRiddle ? _riddleType : RiddleType.TEXT,
      'answer': _isRiddle && _riddleType != RiddleType.GPS && _riddleType != RiddleType.DECISION && _riddleType != RiddleType.PATTERN_TRACE ? _answerController.text.trim() : null,
      'patternAnswer': _isRiddle && _riddleType == RiddleType.PATTERN_TRACE ? _patternAnswerController.text.trim() : null,
      'options': _isRiddle && (_riddleType == RiddleType.MULTIPLE_CHOICE || _riddleType == RiddleType.DECISION) ? options : null,
      'decisionNextClueCodes': _isRiddle && _riddleType == RiddleType.DECISION ? decisionCodes : null,
      'hint1': _isRiddle && _riddleType != RiddleType.GPS && _riddleType != RiddleType.DECISION ? _hint1Controller.text.trim() : null,
      'hint2': _isRiddle && _riddleType != RiddleType.GPS && _riddleType != RiddleType.DECISION ? _hint2Controller.text.trim() : null,
      'latitude': _isRiddle && _riddleType == RiddleType.GPS ? double.tryParse(latitudeController.text) : null,
      'longitude': _isRiddle && _riddleType == RiddleType.GPS ? double.tryParse(longitudeController.text) : null,
      'radius': _isRiddle && _riddleType == RiddleType.GPS ? double.tryParse(radiusController.text) : null,
      'backgroundImagePath': _isRiddle && _riddleType == RiddleType.GPS ? _backgroundImagePath : null,
      'rewardText': _isRiddle ? _rewardTextController.text.trim() : null,
      'rewardItemId': _isRiddle ? _selectedRewardItemId : null,
      'pathSteps': _isRiddle && _riddleType == RiddleType.PATH_DIRECTION ? _pathSteps : [],
    };
  }

  void setGpsLocation(String lat, String lon, String? radius) {
    setState(() {
      latitudeController.text = lat;
      longitudeController.text = lon;
      if (radius != null) {
        radiusController.text = radius;
      }
    });
  }
  
  void setBackgroundImagePath(String? path) {
    setState(() {
      _backgroundImagePath = path;
    });
  }

  @override
  Widget build(BuildContext context) {
    // ... (restliche build Methode bleibt unverändert)
    return Column(
      children: [
        CheckboxListTile(
          title: const Text('Optionalen Rätseltyp hinzufügen'),
          subtitle: const Text('Spieler muss eine Aufgabe lösen.'),
          value: _isRiddle,
          onChanged: (value) => setState(() => _isRiddle = value ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        if (_isRiddle)
          Padding(
            padding: const EdgeInsets.only(left: 16.0, top: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader(context, 'Rätsel-Details'),
                TextFormField(
                  controller: _questionController,
                  decoration: const InputDecoration(labelText: 'Aufgabenstellung / Frage', hintText: 'z.B. Folge der alten Piratenkarte!'),
                  validator: (v) => (v == null || v.isEmpty) ? 'Aufgabenstellung erforderlich' : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<RiddleType>(
                  value: _riddleType,
                  items: const [
                    DropdownMenuItem(value: RiddleType.TEXT, child: Text('Text-Antwort')),
                    DropdownMenuItem(value: RiddleType.MULTIPLE_CHOICE, child: Text('Multiple-Choice')),
                    DropdownMenuItem(value: RiddleType.DECISION, child: Text('Entscheidung (Verzweigung)')),
                    DropdownMenuItem(value: RiddleType.GPS, child: Text('GPS-Ort finden')),
                    DropdownMenuItem(value: RiddleType.PATTERN_TRACE, child: Text('Muster verbinden')),
                    DropdownMenuItem(value: RiddleType.PATH_DIRECTION, child: Text('Wegbeschreibung (Schatzkarte)')),
                  ],
                  onChanged: (value) => setState(() => _riddleType = value ?? RiddleType.TEXT),
                  decoration: const InputDecoration(labelText: 'Art des Rätsels'),
                ),
                const SizedBox(height: 16),
                if (_riddleType == RiddleType.PATH_DIRECTION)
                  _buildPathDirectionRiddleFields(context)
                else if (_riddleType == RiddleType.GPS)
                  _buildGpsRiddleFields(context)
                else if (_riddleType == RiddleType.DECISION)
                  _buildDecisionRiddleFields(context)
                else if (_riddleType == RiddleType.PATTERN_TRACE)
                  _buildPatternTraceRiddleFields(context)
                else
                  _buildTextRiddleFields(context),
                const Divider(height: 40, thickness: 1),
                _buildSectionHeader(context, 'Belohnung bei Rätsel-Lösung'),
                _buildItemDropdown(
                  label: 'Belohnungs-Item (optional)',
                  hint: 'Spieler erhält dieses Item nach dem Lösen des Rätsels',
                  currentValue: _selectedRewardItemId,
                  onChanged: (value) => setState(() => _selectedRewardItemId = value),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _rewardTextController,
                  decoration: const InputDecoration(
                    labelText: 'Belohnungs-Text (optional)',
                    hintText: 'z.B. Gut gemacht, Agent!',
                  ),
                  maxLines: 3,
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildGpsRiddleFields(BuildContext context) {
    return Column(
      children: [
        Center(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.map_outlined),
            label: const Text('Ort auf Karte auswählen'),
            onPressed: widget.onPickLocationOnMap,
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: latitudeController,
          decoration: const InputDecoration(labelText: 'Breitengrad (Latitude)'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (v) => (v == null || v.isEmpty) ? 'Breitengrad erforderlich' : null,
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: longitudeController,
          decoration: const InputDecoration(labelText: 'Längengrad (Longitude)'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (v) => (v == null || v.isEmpty) ? 'Längengrad erforderlich' : null,
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: radiusController,
          decoration: const InputDecoration(labelText: 'Radius in Metern', hintText: 'z.B. 20'),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: (v) => (v == null || v.isEmpty) ? 'Radius erforderlich' : null,
        ),
        const SizedBox(height: 16),
        Center(
          child: widget.isFetchingLocation
              ? const CircularProgressIndicator()
              : OutlinedButton.icon(
                  icon: const Icon(Icons.my_location),
                  label: const Text('Aktuellen Standort eintragen'),
                  onPressed: widget.onGetCurrentLocation,
                ),
        ),
        _buildGpsBackgroundSection(context),
      ],
    );
  }
  
  Widget _buildPathDirectionRiddleFields(BuildContext context) {
    const directions = ['Nord', 'Nordost', 'Ost', 'Südost', 'Süd', 'Südwest', 'West', 'Nordwest'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Schritte der Wegbeschreibung', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (_pathSteps.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Center(child: Text('Füge den ersten Schritt hinzu.')),
          ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _pathSteps.length,
          itemBuilder: (context, index) {
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: DropdownButtonFormField<String>(
                        value: _pathSteps[index].direction,
                        items: directions.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _pathSteps[index] = PathStep(direction: value, distance: _pathSteps[index].distance);
                            });
                          }
                        },
                        decoration: const InputDecoration(labelText: 'Richtung'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        initialValue: _pathSteps[index].distance.toString(),
                        onChanged: (value) {
                           final distance = int.tryParse(value) ?? 0;
                           _pathSteps[index] = PathStep(direction: _pathSteps[index].direction, distance: distance);
                        },
                        decoration: const InputDecoration(labelText: 'Distanz (m)'),
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () => setState(() => _pathSteps.removeAt(index)),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Center(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Schritt hinzufügen'),
            onPressed: () => setState(() => _pathSteps.add(PathStep(direction: 'Nord', distance: 10))),
          ),
        ),
      ],
    );
  }

  Widget _buildPatternTraceRiddleFields(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white12),
          ),
          child: const Text(
            "Punkte-Layout:\n1 - 2 - 3\n4 - 5 - 6\n7 - 8 - 9",
            style: TextStyle(fontFamily: 'monospace', fontSize: 16, height: 1.5),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _patternAnswerController,
          decoration: const InputDecoration(
            labelText: 'Korrekte Muster-Sequenz',
            hintText: 'z.B. 1-3-5-4 (Zahlen 1-9, mit Bindestrich)',
          ),
          validator: (v) {
            if (v == null || v.isEmpty) return 'Muster erforderlich.';
            final pattern = RegExp(r'^[1-9](-[1-9])*$');
            if (!pattern.hasMatch(v)) {
              return 'Ungültiges Format. Nur Zahlen 1-9 mit Bindestrich.';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        _buildSectionHeader(context, 'Gestaffelte Hilfe (Optional)'),
        TextFormField(controller: _hint1Controller, decoration: const InputDecoration(labelText: 'Hilfe nach 2 Fehlversuchen')),
        const SizedBox(height: 8),
        TextFormField(controller: _hint2Controller, decoration: const InputDecoration(labelText: 'Hilfe nach 4 Fehlversuchen')),
      ],
    );
  }

  Widget _buildGpsBackgroundSection(BuildContext context) {
    final hasImage = _backgroundImagePath != null && _backgroundImagePath!.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(top: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          Padding(
            padding: const EdgeInsets.only(top: 8.0, bottom: 12.0),
            child: Text(
              "GPS-Hintergrund (optional)",
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (hasImage)
            Center(
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.0),
                    child: Image.file(
                      File(_backgroundImagePath!),
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    label: const Text('Bild entfernen', style: TextStyle(color: Colors.redAccent)),
                    onPressed: () => setState(() => _backgroundImagePath = null),
                  ),
                ],
              ),
            )
          else
            Center(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: const Text('Hintergrundbild wählen'),
                onPressed: widget.onPickGpsBackgroundImage,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDecisionRiddleFields(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text('Entscheidungs-Optionen & Ziel-Codes', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Text('Gib bis zu 4 Optionen an. Für jede Option muss ein gültiger Ziel-Code einer anderen Station eingegeben werden.', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 16),
        _buildDecisionOptionRow(1, _option1Controller, _decisionCode1Controller),
        _buildDecisionOptionRow(2, _option2Controller, _decisionCode2Controller),
        _buildDecisionOptionRow(3, _option3Controller, _decisionCode3Controller),
        _buildDecisionOptionRow(4, _option4Controller, _decisionCode4Controller),
      ],
    );
  }

  Widget _buildDecisionOptionRow(int number, TextEditingController optionController, TextEditingController codeController) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: TextFormField(
              controller: optionController,
              decoration: InputDecoration(labelText: 'Text für Option $number'),
              validator: (v) {
                if (codeController.text.isNotEmpty && (v == null || v.isEmpty)) {
                  return 'Text erforderlich';
                }
                return null;
              },
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 3,
            child: TextFormField(
              controller: codeController,
              decoration: InputDecoration(labelText: 'Ziel-Code für Option $number'),
              validator: (v) {
                if (optionController.text.isNotEmpty && (v == null || v.isEmpty)) {
                  return 'Ziel-Code erforderlich';
                }
                return null;
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextRiddleFields(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          controller: _answerController,
          decoration: const InputDecoration(labelText: 'Korrekte Antwort'),
          validator: (v) => (v == null || v.isEmpty) ? 'Antwort erforderlich' : null,
        ),
        const SizedBox(height: 16),
        if (_riddleType == RiddleType.MULTIPLE_CHOICE)
          _buildMultipleChoiceFields(context),
        const SizedBox(height: 16),
        _buildSectionHeader(context, 'Gestaffelte Hilfe (Optional)'),
        TextFormField(controller: _hint1Controller, decoration: const InputDecoration(labelText: 'Hilfe nach 2 Fehlversuchen')),
        const SizedBox(height: 8),
        TextFormField(controller: _hint2Controller, decoration: const InputDecoration(labelText: 'Hilfe nach 4 Fehlversuchen')),
      ],
    );
  }

  Widget _buildMultipleChoiceFields(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 8),
      Text('Multiple-Choice Optionen', style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 8),
      TextFormField(controller: _option1Controller, decoration: const InputDecoration(labelText: 'Option 1')),
      const SizedBox(height: 8),
      TextFormField(controller: _option2Controller, decoration: const InputDecoration(labelText: 'Option 2')),
      const SizedBox(height: 8),
      TextFormField(controller: _option3Controller, decoration: const InputDecoration(labelText: 'Option 3')),
      const SizedBox(height: 8),
      TextFormField(controller: _option4Controller, decoration: const InputDecoration(labelText: 'Option 4')),
    ]);
  }

  Widget _buildItemDropdown({
    required String label,
    required String hint,
    required String? currentValue,
    required ValueChanged<String?> onChanged,
  }) {
    final items = List<Item>.from(widget.availableItems)
      ..sort((a, b) => a.name.compareTo(b.name));

    final dropdownItems = [
      const DropdownMenuItem<String>(
        value: null,
        child: Text('Kein Item', style: TextStyle(fontStyle: FontStyle.italic)),
      ),
      ...items.map((item) {
        return DropdownMenuItem<String>(
          value: item.id,
          child: Text(item.name),
        );
      }),
    ];

    final finalValue = items.any((item) => item.id == currentValue) ? currentValue : null;

    return DropdownButtonFormField<String>(
      value: finalValue,
      items: dropdownItems,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
      child: Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20)),
    );
  }
}