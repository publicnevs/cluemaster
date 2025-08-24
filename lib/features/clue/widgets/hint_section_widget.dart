// lib/features/clue/widgets/hint_section_widget.dart

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../../../data/models/clue.dart';

class HintSectionWidget extends StatelessWidget {
  final Clue clue;
  final bool hint1Triggered;
  final bool hint2Triggered;
  final bool isHint2ButtonVisible;
  final Function(int) onShowHint;

  const HintSectionWidget({
    super.key,
    required this.clue,
    required this.hint1Triggered,
    required this.hint2Triggered,
    required this.isHint2ButtonVisible,
    required this.onShowHint,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (hint1Triggered && clue.hint1 != null)
          _buildHintCard(1, clue.hint1!),
        
        if (hint2Triggered && clue.hint2 != null)
          _buildHintCard(2, clue.hint2!),

        if (clue.hint1 != null && !hint1Triggered)
          _buildHintRequestButton(1),

        if (isHint2ButtonVisible && !hint2Triggered)
          _buildHintRequestButton(2),
      ],
    );
  }

  Widget _buildHintCard(int level, String hintText) {
    return Card(
      margin: const EdgeInsets.only(top: 24),
      color: Colors.amber.withOpacity(0.2),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            const Icon(Icons.lightbulb_outline, color: Colors.amber),
            const SizedBox(width: 12),
            Expanded(child: MarkdownBody(data: "Hilfe $level: $hintText")),
          ],
        ),
      ),
    ); 
  }

  Widget _buildHintRequestButton(int hintLevel) {
    return Padding(
      padding: const EdgeInsets.only(top: 24.0),
      child: OutlinedButton.icon(
        icon: const Icon(Icons.lightbulb_outline),
        label: Text('Hinweis $hintLevel anfordern'),
        onPressed: () => onShowHint(hintLevel),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.amber,
          side: BorderSide(color: Colors.amber.withOpacity(0.5)),
        ),
      ),
    );
  }
}