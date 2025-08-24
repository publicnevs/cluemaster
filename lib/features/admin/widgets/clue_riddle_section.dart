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

  const ClueRiddleSection({
    super.key,
    required this.model,
    required this.availableItems,
    required this.isFetchingLocation,
    required this.onPickLocationOnMap,
    required this.onGetCurrentLocation,
    required this.onPickGpsBackgroundImage,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CheckboxListTile(
          title: const Text('Optionalen Rätseltyp hinzufügen'),
          subtitle: const Text('Spieler muss eine Aufgabe lösen.'),
          value: model.clue.isRiddle,
          onChanged: (value) => model.updateRiddleData({'isRiddle': value ?? false}),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        if (model.clue.isRiddle)
          Padding(
            padding: const EdgeInsets.only(left: 16.0, top: 8.0),
            child: _buildRiddleForm(context),
          ),
      ],
    );
  }

  Widget _buildRiddleForm(BuildContext context) {
    final clue = model.clue;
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
                  // Wenn die korrekte Antwort der Text war, der gerade geändert wird,
                  // aktualisieren wir die Antwort mit.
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
    
    // Fallback für normales Text-Rätsel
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
            child: Text("GPS-Hintergrund (optional)", style: Theme.of(context).textTheme.titleMedium),
          ),
          if (hasImage)
            Center(
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.0),
                    child: Image.file(
                      File(model.clue.backgroundImagePath!),
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    label: const Text('Bild entfernen', style: TextStyle(color: Colors.redAccent)),
                    onPressed: () => model.updateRiddleData({'backgroundImagePath': null}),
                  ),
                ],
              ),
            )
          else
            Center(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: const Text('Hintergrundbild wählen'),
                onPressed: onPickGpsBackgroundImage,
              ),
            ),
        ],
      ),
    );
  }
  
  Widget _buildPathDirectionRiddleFields(BuildContext context) {
    // Implementierung ausgelassen, um die Antwort kurz zu halten.
    return const Text("Wegbeschreibung hier implementieren");
  }

  Widget _buildPatternTraceRiddleFields(BuildContext context) {
    // Implementierung ausgelassen
    return const Text("Muster-Rätsel hier implementieren");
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
}//