// lib/features/admin/widgets/clue_riddle_section.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../data/models/clue.dart';
import '../../../data/models/item.dart';

class ClueRiddleSection extends StatelessWidget {
  final TextEditingController questionController;
  final TextEditingController answerController;
  final TextEditingController patternAnswerController;
  final TextEditingController hint1Controller;
  final TextEditingController hint2Controller;
  final TextEditingController option1Controller;
  final TextEditingController option2Controller;
  final TextEditingController option3Controller;
  final TextEditingController option4Controller;
  final TextEditingController decisionCode1Controller;
  final TextEditingController decisionCode2Controller;
  final TextEditingController decisionCode3Controller;
  final TextEditingController decisionCode4Controller;
  final TextEditingController latitudeController;
  final TextEditingController longitudeController;
  final TextEditingController radiusController;
  final TextEditingController rewardTextController;

  final RiddleType riddleType;
  final bool isFetchingLocation;
  final String? backgroundImagePath;
  final String? selectedRewardItemId;
  final List<Item> availableItems;

  final List<PathStep> pathSteps;
  final Function(int, String?) onPathDirectionChanged;
  final Function(int, String) onPathDistanceChanged;
  final VoidCallback onAddPathStep;
  final Function(int) onRemovePathStep;

  final Function(RiddleType?) onRiddleTypeChanged;
  final VoidCallback onGetCurrentLocation;
  final VoidCallback onPickGpsBackgroundImage;
  final VoidCallback onRemoveGpsBackgroundImage;
  final Function(String?) onRewardItemChanged;
  final VoidCallback onPickLocationOnMap;
  
  final ValueChanged<String> onAnswerChanged;
  final VoidCallback onGenerateGpsBackgroundImageWithAi;


  const ClueRiddleSection({
    super.key,
    required this.questionController,
    required this.answerController,
    required this.patternAnswerController,
    required this.hint1Controller,
    required this.hint2Controller,
    required this.option1Controller,
    required this.option2Controller,
    required this.option3Controller,
    required this.option4Controller,
    required this.decisionCode1Controller,
    required this.decisionCode2Controller,
    required this.decisionCode3Controller,
    required this.decisionCode4Controller,
    required this.latitudeController,
    required this.longitudeController,
    required this.radiusController,
    required this.rewardTextController,
    required this.riddleType,
    required this.isFetchingLocation,
    this.backgroundImagePath,
    this.selectedRewardItemId,
    required this.availableItems,
    required this.pathSteps,
    required this.onPathDirectionChanged,
    required this.onPathDistanceChanged,
    required this.onAddPathStep,
    required this.onRemovePathStep,
    required this.onRiddleTypeChanged,
    required this.onGetCurrentLocation,
    required this.onPickGpsBackgroundImage,
    required this.onRemoveGpsBackgroundImage,
    required this.onRewardItemChanged,
    required this.onPickLocationOnMap,
    required this.onAnswerChanged,
    required this.onGenerateGpsBackgroundImageWithAi,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, top: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(context, 'Rätsel-Details'),
          TextFormField(
            controller: questionController,
            decoration: const InputDecoration(labelText: 'Aufgabenstellung / Frage', hintText: 'z.B. Folge der alten Piratenkarte!'),
            validator: (v) => (v == null || v.isEmpty) ? 'Aufgabenstellung erforderlich' : null,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<RiddleType>(
            value: riddleType,
            items: const [
              DropdownMenuItem(value: RiddleType.TEXT, child: Text('Text-Antwort')),
              DropdownMenuItem(value: RiddleType.MULTIPLE_CHOICE, child: Text('Multiple-Choice')),
              DropdownMenuItem(value: RiddleType.DECISION, child: Text('Entscheidung (Verzweigung)')),
              DropdownMenuItem(value: RiddleType.GPS, child: Text('GPS-Ort finden')),
              DropdownMenuItem(value: RiddleType.PATTERN_TRACE, child: Text('Muster verbinden')),
              DropdownMenuItem(value: RiddleType.PATH_DIRECTION, child: Text('Wegbeschreibung (Schatzkarte)')),
            ],
            onChanged: onRiddleTypeChanged,
            decoration: const InputDecoration(labelText: 'Art des Rätsels'),
          ),
          const SizedBox(height: 16),
          if (riddleType == RiddleType.PATH_DIRECTION)
            _buildPathDirectionRiddleFields(context)
          else if (riddleType == RiddleType.GPS)
            _buildGpsRiddleFields(context)
          else if (riddleType == RiddleType.DECISION)
            _buildDecisionRiddleFields(context)
          else if (riddleType == RiddleType.PATTERN_TRACE)
            _buildPatternTraceRiddleFields(context)
          else
            _buildTextRiddleFields(context),
          const Divider(height: 40, thickness: 1),
          _buildSectionHeader(context, 'Belohnung bei Rätsel-Lösung'),
          _buildItemDropdown(
            label: 'Belohnungs-Item (optional)',
            hint: 'Spieler erhält dieses Item nach dem Lösen des Rätsels',
            currentValue: selectedRewardItemId,
            onChanged: onRewardItemChanged,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: rewardTextController,
            decoration: const InputDecoration(
              labelText: 'Belohnungs-Text (optional)',
              hintText: 'z.B. Gut gemacht, Agent!',
            ),
            maxLines: 3,
          ),
        ],
      ),
    );
  }
  
  // HINZUGEFÜGT: Fehlende Methode für CR23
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
          controller: patternAnswerController,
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
        TextFormField(controller: hint1Controller, decoration: const InputDecoration(labelText: 'Hilfetext 1 (manuell anforderbar)')),
        const SizedBox(height: 8),
        TextFormField(controller: hint2Controller, decoration: const InputDecoration(labelText: 'Hilfetext 2 (manuell anforderbar)')),
      ],
    );
  }

  Widget _buildTextRiddleFields(BuildContext context) {
    return Column(
      children: [
        if (riddleType != RiddleType.MULTIPLE_CHOICE)
          TextFormField(
            controller: answerController,
            decoration: const InputDecoration(labelText: 'Korrekte Antwort'),
            validator: (v) => (v == null || v.isEmpty) ? 'Antwort erforderlich' : null,
          ),
        const SizedBox(height: 16),
        if (riddleType == RiddleType.MULTIPLE_CHOICE)
          _buildMultipleChoiceFields(context),
        const SizedBox(height: 16),
        _buildSectionHeader(context, 'Gestaffelte Hilfe (Optional)'),
        TextFormField(controller: hint1Controller, decoration: const InputDecoration(labelText: 'Hilfetext 1 (manuell anforderbar)')),
        const SizedBox(height: 8),
        TextFormField(controller: hint2Controller, decoration: const InputDecoration(labelText: 'Hilfetext 2 (manuell anforderbar)')),
      ],
    );
  }

  Widget _buildMultipleChoiceFields(BuildContext context) {
    Widget buildOptionRow(TextEditingController controller) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          children: [
            Radio<String>(
              value: controller.text,
              groupValue: answerController.text,
              onChanged: (value) {
                if (value != null) {
                  onAnswerChanged(value);
                }
              },
              toggleable: true,
            ),
            Expanded(
              child: TextFormField(
                controller: controller,
                decoration: const InputDecoration(hintText: 'Antwortoption...'),
                onChanged: (value) {
                  // Wenn der Text der aktuell ausgewählten Antwort geändert wird,
                  // wird der gespeicherte Antwortwert direkt mit aktualisiert.
                  if (answerController.text == controller.text && value != controller.text) {
                     onAnswerChanged(value);
                  }
                },
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text('Multiple-Choice Optionen (die ausgewählte ist die richtige Antwort)', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        buildOptionRow(option1Controller),
        buildOptionRow(option2Controller),
        buildOptionRow(option3Controller),
        buildOptionRow(option4Controller),
      ],
    );
  }
  
  Widget _buildGpsBackgroundSection(BuildContext context) {
    final hasImage = backgroundImagePath != null && backgroundImagePath!.isNotEmpty;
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
                      File(backgroundImagePath!),
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    label: const Text('Bild entfernen', style: TextStyle(color: Colors.redAccent)),
                    onPressed: onRemoveGpsBackgroundImage,
                  ),
                ],
              ),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: const Text('Galerie'),
                  onPressed: onPickGpsBackgroundImage,
                ),
                const SizedBox(width: 16),
                OutlinedButton.icon(
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('KI'),
                  onPressed: onGenerateGpsBackgroundImageWithAi,
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.amber),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildPathDirectionRiddleFields(BuildContext context) {
    const directions = ['Nord', 'Nordost', 'Ost', 'Südost', 'Süd', 'Südwest', 'West', 'Nordwest'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Schritte der Wegbeschreibung', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (pathSteps.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Center(child: Text('Füge den ersten Schritt hinzu.')),
          ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: pathSteps.length,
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
                        value: pathSteps[index].direction,
                        items: directions.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                        onChanged: (value) => onPathDirectionChanged(index, value),
                        decoration: const InputDecoration(labelText: 'Richtung'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        initialValue: pathSteps[index].distance.toString(),
                        onChanged: (value) => onPathDistanceChanged(index, value),
                        decoration: const InputDecoration(labelText: 'Distanz (m)'),
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () => onRemovePathStep(index),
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
            onPressed: onAddPathStep,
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
            onPressed: onPickLocationOnMap,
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
          child: isFetchingLocation
              ? const CircularProgressIndicator()
              : OutlinedButton.icon(
                  icon: const Icon(Icons.my_location),
                  label: const Text('Aktuellen Standort eintragen'),
                  onPressed: onGetCurrentLocation,
                ),
        ),
        _buildGpsBackgroundSection(context),
      ],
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
        _buildDecisionOptionRow(1, option1Controller, decisionCode1Controller),
        _buildDecisionOptionRow(2, option2Controller, decisionCode2Controller),
        _buildDecisionOptionRow(3, option3Controller, decisionCode3Controller),
        _buildDecisionOptionRow(4, option4Controller, decisionCode4Controller),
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
  
  Widget _buildItemDropdown({
    required String label,
    required String hint,
    required String? currentValue,
    required ValueChanged<String?> onChanged,
  }) {
    final items = List<Item>.from(availableItems)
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
      // KORRIGIERT: 'value' zu 'initialValue' bei `DropdownButtonFormField`
      initialValue: finalValue,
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