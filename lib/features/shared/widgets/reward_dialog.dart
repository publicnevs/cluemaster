import 'dart:io';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import '../../../data/models/item.dart';

// KORREKTUR: Das Widget wurde umgestaltet und flexibler gemacht.
class RewardDialog extends StatelessWidget {
  final Item item;
  final String title;
  final String? hintText;

  const RewardDialog({
    super.key,
    required this.item,
    this.title = 'Gegenstand erhalten!',
    this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: ListBody(
          children: <Widget>[
            _buildItemThumbnail(item, Colors.amber),
            const SizedBox(height: 20),
            Text(item.name,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(color: Colors.amber)),
            if (item.description != null && item.description!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(item.description!, textAlign: TextAlign.center),
            ],
            if (hintText != null) ...[
              const SizedBox(height: 16),
              Text(
                hintText!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.white70),
              ),
            ]
          ],
        ),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: <Widget>[
        ElevatedButton.icon(
          icon: const Icon(Icons.check),
          label: const Text('Super!'),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }

  Widget _buildItemThumbnail(Item item, Color accentColor) {
    if (item.thumbnailPath.startsWith('ICON:')) {
      final iconName = item.thumbnailPath.replaceFirst('ICON:', '');
      IconData iconData;
      switch (iconName) {
        case 'highlight':
          iconData = Icons.highlight;
          break;
        case 'password':
          iconData = Icons.password;
          break;
        default:
          iconData = Icons.construction;
      }
      return Icon(iconData, size: 80, color: accentColor);
    } else if (item.thumbnailPath.isNotEmpty) {
      if (item.thumbnailPath.startsWith('file://')) {
        return Image.file(File(item.thumbnailPath.replaceFirst('file://', '')),
            height: 80, fit: BoxFit.contain);
      } else {
        return Image.asset(item.thumbnailPath,
            height: 80, fit: BoxFit.contain);
      }
    }
    return Icon(Icons.category_outlined, size: 80, color: Colors.white38);
  }
}

// Die alte Funktion wird beibehalten, um Kompatibilität zu gewährleisten,
// aber intern verwendet sie jetzt das neue Widget.
Future<void> showItemRewardDialog(BuildContext context, Item item) async {
  final confettiController = ConfettiController(duration: const Duration(seconds: 2));
  
  Future.delayed(const Duration(milliseconds: 100), () {
    confettiController.play();
  });

  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return Stack(
        alignment: Alignment.center,
        children: [
          RewardDialog(item: item), // HIER WIRD DAS NEUE WIDGET VERWENDET
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                Colors.green,
                Colors.blue,
                Colors.pink,
                Colors.orange,
                Colors.purple
              ],
            ),
          ),
        ],
      );
    },
  );
}

