// lib/features/admin/widgets/clue_linking_section.dart

import 'package:flutter/material.dart';
import '../../../data/models/clue.dart';

class ClueLinkingSection extends StatelessWidget {
  final bool isFinalClue;
  final Function(bool?) onFinalClueChanged;
  final TextEditingController nextClueCodeController;
  final bool autoTriggerNextClue;
  final Function(bool?) onAutoTriggerChanged;
  final RiddleType riddleType; // Benötigt, um bei Entscheidungen auszublenden

  const ClueLinkingSection({
    super.key,
    required this.isFinalClue,
    required this.onFinalClueChanged,
    required this.nextClueCodeController,
    required this.autoTriggerNextClue,
    required this.onAutoTriggerChanged,
    required this.riddleType,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nächster Schritt',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20),
        ),
        const SizedBox(height: 8),
        CheckboxListTile(
          title: const Text('Dies ist die finale Station der Mission'),
          subtitle: const Text('Beendet die Mission, wenn der Spieler hier ankommt.'),
          value: isFinalClue,
          onChanged: onFinalClueChanged,
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        // Blendet die folgenden Optionen aus, wenn es die finale Station ist ODER ein Entscheidungsrätsel
        if (!isFinalClue && riddleType != RiddleType.decision) ...[
          const SizedBox(height: 16),
          TextFormField(
            controller: nextClueCodeController,
            decoration: const InputDecoration(
              labelText: 'Code für nächste Station (optional)',
              hintText: 'z.B. ADLER3',
            ),
          ),
          CheckboxListTile(
            title: const Text('Nächste Station automatisch starten'),
            subtitle: const Text('Animiert die Eingabe des nächsten Codes.'),
            value: autoTriggerNextClue,
            onChanged: onAutoTriggerChanged,
            controlAffinity: ListTileControlAffinity.leading,
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ]
      ],
    );
  }
}