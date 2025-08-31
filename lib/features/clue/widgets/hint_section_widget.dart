// lib/features/clue/widgets/hint_section_widget.dart

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../../../data/models/clue.dart';

class HintSectionWidget extends StatelessWidget {
  final Clue clue;
  final bool hint1Triggered;
  final bool hint2Triggered;
  final bool solutionTriggered;
  final Function(int) onShowHint;

  const HintSectionWidget({
    super.key,
    required this.clue,
    required this.hint1Triggered,
    required this.hint2Triggered,
    required this.solutionTriggered,
    required this.onShowHint,
  });

  @override
  Widget build(BuildContext context) {
    // KORREKTUR: Zeigt nichts an, wenn keine Hinweise ausgelöst wurden.
    if (!clue.help.hasHints || (!hint1Triggered && !hint2Triggered && !solutionTriggered)) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        const Divider(height: 40),
        if (hint1Triggered && clue.help.hint1 != null)
          _buildHintCard(1, clue.help.hint1!, Icons.lightbulb_outline, Colors.amber),
        
        if (hint2Triggered && clue.help.hint2 != null)
          _buildHintCard(2, clue.help.hint2!, Icons.lightbulb, Colors.orange),

        if (solutionTriggered && clue.help.solution != null)
          _buildHintCard(3, clue.help.solution!, Icons.vpn_key, Colors.redAccent),
      ],
    );
  }

  Widget _buildHintCard(int level, String hintText, IconData icon, Color color) {
    String title;
    if (level == 1) {
      title = "Hilfe 1";
    } else if (level == 2) {
      title = "Hilfe 2";
    } else {
      title = "Lösung";
    }

    return Card(
      margin: const EdgeInsets.only(top: 16),
      color: color.withOpacity(0.2),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(child: MarkdownBody(data: "**$title:** $hintText")),
          ],
        ),
      ),
    ); 
  }
}

