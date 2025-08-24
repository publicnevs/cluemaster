// lib/features/admin/widgets/clue_riddle_section.dart

import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../data/models/clue.dart';
import '../../../data/models/item.dart';
import '../state/clue_editor_model.dart';

class ClueRiddleSection extends StatelessWidget {
  final ClueEditorModel model;
  final List<Item> availableItems;
  final bool isFetchingLocation;
  final VoidCallback onPickLocationOnMap;
  final VoidCallback onGetCurrentLocation;
  final VoidCallback onPickGpsBackgroundImage;
  final VoidCallback onGenerateAiImage;

  const ClueRiddleSection({
    super.key,
    required this.model,
    required this.availableItems,
    required this.isFetchingLocation,
    required this.onPickLocationOnMap,
    required this.onGetCurrentLocation,
    required this.onPickGpsBackgroundImage,
    required this.onGenerateAiImage,
  });

  @override
  Widget build(BuildContext context) {
    // Using a ListView to prevent potential overflow issues within the tab.
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        CheckboxListTile(
          title: const Text('Optionalen Rätseltyp hinzufügen'),
          subtitle: const Text('Spieler muss eine Aufgabe lösen.'),
          value: model.clue.isRiddle,
          onChanged: (value) {
            // BUG FIX: The 'isRiddle' property is a getter based on 'question'.
            // To enable/disable the riddle, we must modify the 'question' field.
            if (value == true) {
              // If enabling the riddle and the question is currently empty,
              // provide a default value to make 'isRiddle' return true.
              if (model.clue.question == null || model.clue.question!.isEmpty) {
                model.updateRiddleData({'question': 'Neue Frage'});
              }
            } else {
              // To disable the riddle, we set the question to null.
              // This will make 'isRiddle' return false and hide the form.
              model.updateRiddleData({'question': null});
            }
          },
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        if (model.clue.isRiddle)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: _buildRiddleForm(context),
          ),
      ],
    );
  }

  Widget _buildRiddleForm(BuildContext context) {
    final clue = model.clue;

    // Debounce timer to avoid updating the model on every keystroke
    Timer? debounce;
    void updateModelWithDebounce(Map<String, dynamic> data) {
      if (debounce?.isActive ?? false) debounce!.cancel();
      debounce = Timer(const Duration(milliseconds: 400), () {
        model.updateRiddleData(data);
      });
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, 'Rätsel-Details'),
        TextFormField(
          initialValue: clue.question ?? '',
          decoration: const InputDecoration(labelText: 'Aufgabenstellung / Frage', hintText: 'z.B. Folge der alten Piratenkarte!'),
          validator: (v) => (v == null || v.isEmpty) ? 'Aufgabenstellung erforderlich' : null,
          onChanged: (value) => updateModelWithDebounce({'question': value}),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<RiddleType>(
          value: clue.riddleType,
          items: const [
            DropdownMenuItem(value: RiddleType.TEXT, child: Text('Text-Antwort')),
            DropdownMenuItem(value: RiddleType.MULTIPLE_CHOICE, child: Text('Multiple-Choice')),
            DropdownMenuItem(value: RiddleType.DECISION, child: Text('Entscheidung (Verzweigung)')),
            DropdownMenuItem(value: RiddleType.GPS, child: Text('GPS-Ort finden')),
            DropdownMenuItem(value: RiddleType.PATTERN_TRACE, child: Text('Muster verbinden')),
            DropdownMenuItem(value: RiddleType.PATH_DIRECTION, child: Text('Wegbeschreibung (Schatzkarte)')),
          ],
          onChanged: (value) => model.updateRiddleData({'riddleType': value ?? RiddleType.TEXT}),
          decoration: const InputDecoration(labelText: 'Art des Rätsels'),
        ),
        const SizedBox(height: 16),
        if (clue.riddleType == RiddleType.PATH_DIRECTION)
          _buildPathDirectionRiddleFields(context)
        else if (clue.riddleType == RiddleType.GPS)
          _buildGpsRiddleFields(context)
        else if (clue.riddleType == RiddleType.DECISION)
          _buildDecisionRiddleFields(context)
        else if (clue.riddleType == RiddleType.PATTERN_TRACE)
          _buildPatternTraceRiddleFields(context)
        else
          _buildTextRiddleFields(context),
        const Divider(height: 40, thickness: 1),
        _buildSectionHeader(context, 'Belohnung bei Rätsel-Lösung'),
        _buildItemDropdown(
          label: 'Belohnungs-Item (optional)',
          hint: 'Spieler erhält dieses Item nach dem Lösen des Rätsels',
          currentValue: clue.rewardItemId,
          onChanged: (value) => model.updateRiddleData({'rewardItemId': value}),
        ),
        const SizedBox(height: 16),
        TextFormField(
          initialValue: clue.rewardText ?? '',
          decoration: const InputDecoration(labelText: 'Belohnungs-Text (optional)', hintText: 'z.B. Gut gemacht, Agent!'),
          maxLines: 3,
          onChanged: (value) => updateModelWithDebounce({'rewardText': value}),
        ),
      ],
    );
  }

  Widget _buildDecisionRiddleFields(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Entscheidungs-Optionen & Ziel-Codes', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        for (int i = 0; i < 4; i++) _buildDecisionOptionRow(i),
      ],
    );
  }

  Widget _buildDecisionOptionRow(int index) {
    final clue = model.clue;
    final text = (clue.options?.length ?? 0) > index ? clue.options![index] : '';
    final code = (clue.decisionNextClueCodes?.length ?? 0) > index ? clue.decisionNextClueCodes![index] : '';
    final autoTrigger = (clue.decisionAutoTriggers?.length ?? 0) > index ? clue.decisionAutoTriggers![index] : true;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 2,
            child: TextFormField(
              initialValue: code,
              decoration: InputDecoration(labelText: 'Ziel-Code ${index + 1}'),
              onChanged: (value) {
                final codes = List<String>.from(clue.decisionNextClueCodes ?? List.filled(4, ''));
                codes[index] = value;
                model.updateRiddleData({'decisionNextClueCodes': codes});
              },
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 3,
            child: TextFormField(
              initialValue: text,
              decoration: InputDecoration(labelText: 'Text für Option ${index + 1}'),
              onChanged: (value) {
                final options = List<String>.from(clue.options ?? List.filled(4, ''));
                options[index] = value;
                model.updateRiddleData({'options': options});
              },
            ),
          ),
          Tooltip(
            message: 'Nächste Station automatisch starten',
            child: Checkbox(
              value: autoTrigger,
              onChanged: (value) {
                final triggers = List<bool>.from(clue.decisionAutoTriggers ?? List.filled(4, true));
                triggers[index] = value ?? true;
                model.updateRiddleData({'decisionAutoTriggers': triggers});
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextRiddleFields(BuildContext context) {
    if (model.clue.riddleType == RiddleType.MULTIPLE_CHOICE) {
      final clue = model.clue;
      final options = List<String>.from(clue.options ?? []);
      while (options.length < 6) {
        options.add('');
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Optionen & Korrekte Antwort', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (int i = 0; i < 6; i++)
            RadioListTile<String>(
              contentPadding: EdgeInsets.zero,
              title: TextFormField(
                initialValue: options[i],
                decoration: InputDecoration(labelText: 'Option ${i + 1}'),
                onChanged: (value) {
                  final currentAnswer = model.clue.answer;
                  if (currentAnswer == options[i]) {
                    model.updateRiddleData({'answer': value});
                  }
                  options[i] = value;
                  model.updateRiddleData({'options': options});
                },
              ),
              value: options[i],
              groupValue: clue.answer,
              onChanged: (value) {
                if (value != null && value.isNotEmpty) {
                  model.updateRiddleData({'answer': value});
                }
              },
            ),
          const SizedBox(height: 16),
          _buildHintFields(context),
        ],
      );
    }
    
    return Column(
      children: [
        TextFormField(
          initialValue: model.clue.answer ?? '',
          decoration: const InputDecoration(labelText: 'Korrekte Antwort'),
          onChanged: (value) => model.updateRiddleData({'answer': value}),
          validator: (v) => (v == null || v.isEmpty) ? 'Antwort erforderlich' : null,
        ),
        const SizedBox(height: 16),
        _buildHintFields(context),
      ],
    );
  }

  Widget _buildHintFields(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, 'Gestaffelte Hilfe (Optional)'),
        TextFormField(
          initialValue: model.clue.hint1 ?? '',
          decoration: const InputDecoration(labelText: 'Hilfe nach 2 Fehlversuchen'),
          onChanged: (value) => model.updateRiddleData({'hint1': value})
        ),
        const SizedBox(height: 8),
        TextFormField(
          initialValue: model.clue.hint2 ?? '',
          decoration: const InputDecoration(labelText: 'Hilfe nach 4 Fehlversuchen'),
          onChanged: (value) => model.updateRiddleData({'hint2': value})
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
          initialValue: model.clue.latitude?.toString() ?? '',
          decoration: const InputDecoration(labelText: 'Breitengrad (Latitude)'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (v) => model.updateRiddleData({'latitude': double.tryParse(v)}),
          validator: (v) => (v == null || v.isEmpty || double.tryParse(v) == null) ? 'Breitengrad erforderlich' : null,
        ),
        const SizedBox(height: 8),
        TextFormField(
          initialValue: model.clue.longitude?.toString() ?? '',
          decoration: const InputDecoration(labelText: 'Längengrad (Longitude)'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (v) => model.updateRiddleData({'longitude': double.tryParse(v)}),
          validator: (v) => (v == null || v.isEmpty || double.tryParse(v) == null) ? 'Längengrad erforderlich' : null,
        ),
        const SizedBox(height: 8),
        TextFormField(
          initialValue: model.clue.radius?.toString() ?? '20',
          decoration: const InputDecoration(labelText: 'Radius in Metern'),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (v) => model.updateRiddleData({'radius': double.tryParse(v)}),
          validator: (v) => (v == null || v.isEmpty || int.tryParse(v) == null) ? 'Radius erforderlich' : null,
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

  Widget _buildGpsBackgroundSection(BuildContext context) {
    final hasImage = model.clue.backgroundImagePath != null && model.clue.backgroundImagePath!.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(top: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          Padding(
            padding: const EdgeInsets.only(top: 8.0, bottom: 12.0),
            child: Text("Hintergrundbild (optional)", style: Theme.of(context).textTheme.titleMedium),
          ),
          if (hasImage)
            Center(
              child: Column(
                children: [
                  ClipRRect(borderRadius: BorderRadius.circular(8.0), child: Image.file(File(model.clue.backgroundImagePath!), height: 150, width: double.infinity, fit: BoxFit.cover)),
                  const SizedBox(height: 8),
                  TextButton.icon(icon: const Icon(Icons.delete_outline, color: Colors.redAccent), label: const Text('Bild entfernen', style: TextStyle(color: Colors.redAccent)), onPressed: () => model.updateRiddleData({'backgroundImagePath': null})),
                ],
              ),
            )
          else
            Center(
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                alignment: WrapAlignment.center,
                children: [
                  OutlinedButton.icon(icon: const Icon(Icons.add_photo_alternate_outlined), label: const Text('Galerie'), onPressed: onPickGpsBackgroundImage),
                  OutlinedButton.icon(icon: const Icon(Icons.auto_awesome), label: const Text('KI-Bild'), onPressed: onGenerateAiImage),
                ],
              ),
            ),
        ],
      ),
    );
  }
  
  Widget _buildPathDirectionRiddleFields(BuildContext context) {
    const directions = ['Nord', 'Nordost', 'Ost', 'Südost', 'Süd', 'Südwest', 'West', 'Nordwest'];
    final pathSteps = model.clue.pathSteps;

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
                        onChanged: (value) {
                          if (value != null) {
                            final newSteps = List<PathStep>.from(pathSteps);
                            newSteps[index] = PathStep(direction: value, distance: newSteps[index].distance);
                            model.updateRiddleData({'pathSteps': newSteps});
                          }
                        },
                        decoration: const InputDecoration(labelText: 'Richtung'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        initialValue: pathSteps[index].distance.toString(),
                        onChanged: (value) {
                           final distance = int.tryParse(value) ?? 0;
                           final newSteps = List<PathStep>.from(pathSteps);
                           newSteps[index] = PathStep(direction: newSteps[index].direction, distance: distance);
                           model.updateRiddleData({'pathSteps': newSteps});
                        },
                        decoration: const InputDecoration(labelText: 'Distanz (m)'),
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () {
                        final newSteps = List<PathStep>.from(pathSteps)..removeAt(index);
                        model.updateRiddleData({'pathSteps': newSteps});
                      },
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
            onPressed: () {
              final newSteps = List<PathStep>.from(pathSteps)..add(PathStep(direction: 'Nord', distance: 10));
              model.updateRiddleData({'pathSteps': newSteps});
            },
          ),
        ),
        _buildGpsBackgroundSection(context), // Wiederverwendung für Hintergrundbild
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
          initialValue: model.clue.patternAnswer ?? '',
          decoration: const InputDecoration(
            labelText: 'Korrekte Muster-Sequenz',
            hintText: 'z.B. 1-3-5-4 (Zahlen 1-9, mit Bindestrich)',
          ),
          onChanged: (value) => model.updateRiddleData({'patternAnswer': value}),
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
        _buildHintFields(context),
      ],
    );
  }
  
  Widget _buildSectionHeader(BuildContext context, String title) => Padding(
      padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
      child: Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20)));
      
  Widget _buildItemDropdown({required String label, required String hint, required String? currentValue, required ValueChanged<String?> onChanged}) =>
      DropdownButtonFormField<String>(
        value: availableItems.any((i) => i.id == currentValue) ? currentValue : null,
        items: [
          const DropdownMenuItem<String>(value: null, child: Text('Kein Item', style: TextStyle(fontStyle: FontStyle.italic))),
          ...availableItems.map((item) => DropdownMenuItem<String>(value: item.id, child: Text(item.name)))
        ],
        onChanged: onChanged,
        decoration: InputDecoration(labelText: label, hintText: hint),
      );
}
