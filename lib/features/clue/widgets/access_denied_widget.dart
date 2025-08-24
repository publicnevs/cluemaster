// lib/features/clue/widgets/access_denied_widget.dart

import 'package:flutter/material.dart';
import '../../../data/models/item.dart';

class AccessDeniedWidget extends StatelessWidget {
  final Item? requiredItem;

  const AccessDeniedWidget({super.key, this.requiredItem});

  @override
  Widget build(BuildContext context) {
    final itemName = requiredItem?.name ?? 'einem unbekannten Gegenstand';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 80, color: Colors.red.shade300),
            const SizedBox(height: 16),
            const Text(
              'Zugriff gesperrt',
              style: TextStyle(fontSize: 24, color: Colors.white, fontFamily: 'SpecialElite'),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.4),
                children: [
                  const TextSpan(text: 'Du benötigst '),
                  TextSpan(
                    text: itemName,
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.amber),
                  ),
                  const TextSpan(text: ', um diese Information entschlüsseln zu können. Suche an anderen Orten weiter.'),
                ],
              ),
            ),
            const SizedBox(height: 24),
             ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Zurück zur Code-Eingabe'),
            ),
          ],
        ),
      ),
    );
  }
}