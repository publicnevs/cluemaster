// lib/features/clue/widgets/reward_widget.dart

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

class RewardWidget extends StatelessWidget {
  final String? rewardText;

  const RewardWidget({super.key, this.rewardText});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.green.withOpacity(0.2),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_outline,
                color: Colors.greenAccent.withOpacity(0.8), size: 40),
            const SizedBox(height: 12),
            MarkdownBody(
              data: rewardText ?? 'Gut gemacht!',
              styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context))
                  .copyWith(
                      p: const TextStyle(fontSize: 18),
                      textAlign: WrapAlignment.center),
            ),
          ],
        ),
      ),
    );
  }
}