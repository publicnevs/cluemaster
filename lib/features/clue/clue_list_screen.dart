// lib/features/clue/clue_list_screen.dart

import 'package:clue_master/features/home/home_screen.dart';
import 'package:flutter/material.dart';
import '../../data/models/clue.dart';
import '../../data/models/hunt.dart';
import '../../data/models/hunt_progress.dart';
import 'clue_detail_screen.dart';

class ClueListScreen extends StatefulWidget {
  final Hunt hunt;
  final HuntProgress huntProgress;
  // NEU: Parameter, um den GPS-Status zu empfangen
  final bool isLocationTrackingActive;

  const ClueListScreen({
    super.key,
    required this.hunt,
    required this.huntProgress,
    // NEU: Parameter im Konstruktor
    required this.isLocationTrackingActive,
  });

  @override
  State<ClueListScreen> createState() => _ClueListScreenState();
}

class _ClueListScreenState extends State<ClueListScreen> {
  @override
  Widget build(BuildContext context) {
    final viewedEntries = widget.hunt.clues.entries
        .where((entry) => entry.value.hasBeenViewed)
        .toList()
      ..sort((a, b) {
        final timeA = a.value.viewedTimestamp ?? DateTime(1970);
        final timeB = b.value.viewedTimestamp ?? DateTime(1970);
        return timeB.compareTo(timeA);
      });

    return Scaffold(
      appBar: AppBar(title: const Text('Missions-Logbuch')),
      body: viewedEntries.isEmpty
          ? const Center(child: Text('Noch keine Hinweise gefunden.'))
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    itemCount: viewedEntries.length,
                    separatorBuilder: (_, __) => const Divider(color: Colors.white12),
                    itemBuilder: (context, index) {
                      final code = viewedEntries[index].key;
                      final clue = viewedEntries[index].value;

                      IconData leadingIcon;
                      switch (clue.type) {
                        case 'text':
                          leadingIcon = Icons.description_outlined;
                          break;
                        case 'image':
                          leadingIcon = Icons.image_outlined;
                          break;
                        case 'audio':
                          leadingIcon = Icons.audiotrack_outlined;
                          break;
                        case 'video':
                          leadingIcon = Icons.movie_outlined;
                          break;
                        default:
                          leadingIcon = Icons.visibility_outlined;
                      }

                      if (clue.isGpsRiddle) {
                        leadingIcon = Icons.location_on_outlined;
                      } else if (clue.isRiddle) {
                        leadingIcon = Icons.extension_outlined;
                      }

                      final displayName = (clue.name != null && clue.name!.isNotEmpty)
                          ? '${clue.name} ($code)'
                          : 'Station: $code';

                      Widget subtitleWidget;
                      final baseStyle = TextStyle(color: Colors.grey[400]);
                      final highlightStyle = TextStyle(color: Colors.amber[300], fontStyle: FontStyle.italic);

                      if (clue.isDecisionRiddle) {
                        subtitleWidget = Text('Nächster Schritt: Mehrere Optionen', style: highlightStyle);
                      } else if (clue.solved && clue.nextClueCode != null && clue.nextClueCode!.isNotEmpty) {
                        subtitleWidget = Text('Nächster Code: ${clue.nextClueCode}', style: highlightStyle);
                      } else if (clue.solved && !clue.isFinalClue) {
                        subtitleWidget = Text('Nächster Code: Unbekannt', style: baseStyle.copyWith(color: Colors.orangeAccent));
                      } else {
                        subtitleWidget = Text(
                          clue.question ?? clue.description ?? clue.content,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: baseStyle,
                        );
                      }

                      return ListTile(
                        leading: Icon(leadingIcon),
                        title: Text(displayName),
                        subtitle: subtitleWidget,
                        trailing: null,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ClueDetailScreen(
                                hunt: widget.hunt,
                                clue: clue,
                                huntProgress: widget.huntProgress,
                                // KORREKTUR: GPS-Status hier weitergeben
                                isLocationTrackingActive: widget.isLocationTrackingActive,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    onPressed: () {
                      Navigator.of(context).popUntil(
                          ModalRoute.withName(HomeScreen.routeName));
                    },
                    icon: const Icon(Icons.keyboard_outlined),
                    label: const Text('Neuen Code eingeben'),
                  ),
                ),
              ],
            ),
    );
  }
}