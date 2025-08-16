// lib/features/admin/widgets/clue_riddle_section.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:clue_master/data/models/clue.dart';
import 'package:clue_master/data/models/hunt.dart';

import 'item_selector_field.dart';

class ClueRiddleSection extends StatelessWidget {
  // Controllers
  final TextEditingController questionController;
  final TextEditingController answerController;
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
  final TextEditingController nextClueCodeController;

  // State vom Parent
  final RiddleType riddleType;
  final bool isFetchingLocation;
  final String? backgroundImagePath;
  final String? selectedRewardItemId;
  final bool isFinalClue;
  final bool autoTriggerNextClue;
  final Hunt hunt;

  // Callbacks
  final Function(RiddleType?) onRiddleTypeChanged;
  final VoidCallback onGetCurrentLocation;
  final VoidCallback onPickGpsBackgroundImage;
  final VoidCallback onRemoveGpsBackgroundImage;
  final Function(String?) onRewardItemChanged;
  final Function(bool?) onFinalClueChanged;
  final Function(bool?) onAutoTriggerChanged;

  const ClueRiddleSection({
    super.key,
    // Controller
    required this.questionController,
    required this.answerController,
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
    required this.nextClueCodeController,
    // State
    required this.riddleType,
    required this.isFetchingLocation,
    this.backgroundImagePath,
    this.selectedRewardItemId,
    required this.isFinalClue,
    required this.autoTriggerNextClue,
    required this.hunt,
    // Callbacks
    required this.onRiddleTypeChanged,
    required this.onGetCurrentLocation,
    required this.onPickGpsBackgroundImage,
    required this.onRemoveGpsBackgroundImage,
    required this.onRewardItemChanged,
    required this.onFinalClueChanged,
    required this.onAutoTriggerChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(context, 'Rätsel'),
          DropdownButtonFormField<RiddleType>(
            value: riddleType,
            onChanged: onRiddleTypeChanged,
            decoration: const InputDecoration(labelText: 'Rätseltyp'),
            items: const [
              DropdownMenuItem(value: RiddleType.TEXT, child: Text('Freitext')),
              DropdownMenuItem(value: RiddleType.MULTIPLE_CHOICE, child: Text('Multiple Choice')),
              DropdownMenuItem(value: RiddleType.GPS, child: Text('GPS / Ort finden')),
            ],
          ),
          const SizedBox(height: 16),

          // Frage
          TextFormField(
            controller: questionController,
            decoration: const InputDecoration(
              labelText: 'Frage / Aufgabe',
              hintText: 'Was soll der Spieler lösen?',
            ),
            maxLines: 2,
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'Bitte eine Frage/Aufgabe angeben.';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Rätsel-typ-spezifische Sektion
          if (riddleType == RiddleType.TEXT || riddleType == RiddleType.MULTIPLE_CHOICE)
            _buildTextOrMcSection(context),

          if (riddleType == RiddleType.GPS)
            _buildGpsSection(context),

          const SizedBox(height: 24),
          _sectionHeader(context, 'Allgemein (optional)'),

          // Belohnungs-Text (wird nach Erfolg angezeigt)
          TextFormField(
            controller: rewardTextController,
            decoration: const InputDecoration(
              labelText: 'Belohnungstext (optional)',
              hintText: 'Wird nach erfolgreicher Lösung angezeigt',
            ),
            maxLines: 2,
          ),
          const SizedBox(height: 12),

          // Nächster Code (falls nicht final)
          TextFormField(
            controller: nextClueCodeController,
            decoration: const InputDecoration(
              labelText: 'Nächster Code (optional)',
              hintText: 'Code der nächsten Station',
            ),
          ),

          // Finaler Hinweis / Auto-Trigger
          SwitchListTile(
            value: isFinalClue,
            onChanged: onFinalClueChanged,
            title: const Text('Finaler Hinweis'),
            subtitle: const Text('Schließt die Mission ab und öffnet die Auswertung'),
          ),
          SwitchListTile(
            value: autoTriggerNextClue,
            onChanged: onAutoTriggerChanged,
            title: const Text('Nächsten Code automatisch aktivieren'),
            subtitle: const Text('Nach Erfolg automatisch zur nächsten Station springen'),
          ),

          const SizedBox(height: 24),
          _sectionHeader(context, 'Optionale Belohnung (Item)'),
          const SizedBox(height: 8),

          // >>> Hier binden wir Hunt- + Globale Items ein
          ItemSelectorField(
            hunt: hunt,
            label: 'Belohnungs-Gegenstand',
            value: selectedRewardItemId,
            onChanged: onRewardItemChanged,
            noneText: '— keines —',
          ),
        ],
      ),
    );
  }

  // ---- Hilfs-Widgets --------------------------------------------------------

  Widget _buildTextOrMcSection(BuildContext context) {
    final isMc = riddleType == RiddleType.MULTIPLE_CHOICE;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Antwort (nur bei Text-Rätsel)
        if (!isMc) ...[
          TextFormField(
            controller: answerController,
            decoration: const InputDecoration(
              labelText: 'Korrekte Antwort',
              hintText: 'Groß-/Kleinschreibung egal; nur A-Z/0-9',
            ),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9 ]'))],
          ),
          const SizedBox(height: 12),
        ],

        // Multiple Choice Optionen + optionale Verzweigungscodes
        if (isMc) ...[
          _mcRow('Option 1', option1Controller, 'Nächster Code (optional)', decisionCode1Controller),
          const SizedBox(height: 8),
          _mcRow('Option 2', option2Controller, 'Nächster Code (optional)', decisionCode2Controller),
          const SizedBox(height: 8),
          _mcRow('Option 3', option3Controller, 'Nächster Code (optional)', decisionCode3Controller),
          const SizedBox(height: 8),
          _mcRow('Option 4', option4Controller, 'Nächster Code (optional)', decisionCode4Controller),
          const SizedBox(height: 12),
          Text(
            'Hinweis: Lasse „Nächster Code“ leer, wenn nur die richtige Antwort weiterführen soll.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
        ],

        // Hinweise
        TextFormField(
          controller: hint1Controller,
          decoration: const InputDecoration(labelText: 'Hinweis 1 (optional)'),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: hint2Controller,
          decoration: const InputDecoration(labelText: 'Hinweis 2 (optional)'),
        ),
      ],
    );
  }

  Widget _mcRow(
    String labelLeft,
    TextEditingController controllerLeft,
    String labelRight,
    TextEditingController controllerRight,
  ) {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: controllerLeft,
            decoration: InputDecoration(labelText: labelLeft),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextFormField(
            controller: controllerRight,
            decoration: InputDecoration(labelText: labelRight),
          ),
        ),
      ],
    );
  }

  Widget _buildGpsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Koordinaten + Radius
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: latitudeController,
                decoration: const InputDecoration(labelText: 'Breite (Lat)'),
                keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: longitudeController,
                decoration: const InputDecoration(labelText: 'Länge (Lon)'),
                keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: radiusController,
          decoration: const InputDecoration(labelText: 'Radius (m)'),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        const SizedBox(height: 12),

        Align(
          alignment: Alignment.centerLeft,
          child: ElevatedButton.icon(
            onPressed: isFetchingLocation ? null : onGetCurrentLocation,
            icon: const Icon(Icons.my_location),
            label: Text(isFetchingLocation ? 'ermittle Standort…' : 'Aktuellen Standort eintragen'),
          ),
        ),

        const SizedBox(height: 16),
        Text('Karten-/Hintergrundbild (optional)',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),

        Row(
          children: [
            ElevatedButton.icon(
              onPressed: onPickGpsBackgroundImage,
              icon: const Icon(Icons.image_outlined),
              label: const Text('Bild wählen'),
            ),
            const SizedBox(width: 12),
            if (backgroundImagePath != null && backgroundImagePath!.isNotEmpty)
              TextButton.icon(
                onPressed: onRemoveGpsBackgroundImage,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Entfernen'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (backgroundImagePath != null && backgroundImagePath!.isNotEmpty)
          Container(
            constraints: const BoxConstraints(maxHeight: 160),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white24),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Image.file(
              File(backgroundImagePath!.replaceFirst('file://', '')),
              fit: BoxFit.cover,
            ),
          ),
      ],
    );
  }

  Widget _sectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20),
      ),
    );
  }
}
