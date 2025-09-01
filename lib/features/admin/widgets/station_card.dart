// lib/features/admin/widgets/station_card.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/models/clue.dart';

/// A single card widget representing a station in the editor.
/// It displays key information and allows for quick actions.
class StationCard extends StatefulWidget {
  final Clue clue;
  final List<String> allClueCodes;
  final bool isDeadEnd;
  final bool isUnreachable;
  final bool canDrag; // **KORREKTUR: Fehlender Parameter hinzugefügt**
  final Function(String) onNameChanged;
  final Function(String?) onNextClueChanged;
  final VoidCallback onEdit;
  final VoidCallback onTest;
  final VoidCallback onDuplicate;
  final VoidCallback onDelete;

  const StationCard({
    super.key,
    required this.clue,
    required this.allClueCodes,
    required this.isDeadEnd,
    required this.isUnreachable,
    this.canDrag = true, // **KORREKTUR: Fehlender Parameter hinzugefügt**
    required this.onNameChanged,
    required this.onNextClueChanged,
    required this.onEdit,
    required this.onTest,
    required this.onDuplicate,
    required this.onDelete,
    // Dieser Parameter wird nicht mehr benötigt, kann aber für Abwärtskompatibilität bleiben
    bool isDuplicateCode = false, 
  });

  @override
  State<StationCard> createState() => _StationCardState();
}

class _StationCardState extends State<StationCard> {
  late final TextEditingController _nameController;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.clue.name);
    _nameController.addListener(_onNameControllerChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _nameController.removeListener(_onNameControllerChanged);
    _nameController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(StationCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.clue.name != oldWidget.clue.name &&
        widget.clue.name != _nameController.text) {
      _nameController.text = widget.clue.name ?? '';
    }
  }

  void _onNameControllerChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 750), () {
      if (mounted && _nameController.text != widget.clue.name) {
        widget.onNameChanged(_nameController.text);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4.0), // Reduced margin
      child: InkWell( // Make the whole card tappable for editing
        onTap: widget.onEdit,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0), // Reduced padding
          child: Row(
            children: [
              if (widget.canDrag) // Drag handle
                ReorderableDragStartListener(
                  index: 0, // Index is handled by ReorderableListView
                  child: const MouseRegion(
                    cursor: SystemMouseCursors.grab,
                    child: Padding(
                      padding: EdgeInsets.only(right: 8.0),
                      child: Icon(Icons.drag_handle, color: Colors.grey),
                    ),
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          widget.clue.code,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'monospace',
                          ),
                        ),
                        if (widget.clue.name != null && widget.clue.name!.isNotEmpty)
                          Flexible(
                            child: Padding(
                              padding: const EdgeInsets.only(left: 8.0),
                              child: Text(
                                '- ${widget.clue.name}',
                                style: TextStyle(fontSize: 14, color: Theme.of(context).colorScheme.onSurface),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _buildTypeIndicator(),
                        if (!widget.clue.isFinalClue && widget.clue.riddleType != RiddleType.decision)
                          Padding(
                            padding: const EdgeInsets.only(left: 8.0),
                            child: InkWell(
                              onTap: () async {
                                final selectedCode = await _showNextClueSelectionSheet(context, widget.clue.nextClueCode);
                                if (selectedCode != null) {
                                  widget.onNextClueChanged(selectedCode);
                                }
                              },
                              child: Text(
                                '-> ${widget.clue.nextClueCode ?? 'Kein nächster Code'}', // Display placeholder if null
                                style: TextStyle(
                                  fontSize: 12,
                                  color: widget.clue.nextClueCode != null && widget.clue.nextClueCode!.isNotEmpty ? Colors.grey : Colors.redAccent, // Indicate if not set
                                  decoration: TextDecoration.underline, // Indicate tappable
                                ),
                              ),
                            ),
                          ),
                        _buildCompactValidationWarnings(),
                      ],
                    ),
                  ],
                ),
              ),
              // Action buttons / menu
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: 'Bearbeiten',
                    onPressed: widget.onEdit,
                    color: Colors.blue,
                  ),
                  _buildPopupMenu(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeIndicator() {
    IconData icon;
    Color color = Colors.white70;
    String tooltip;

    if (widget.clue.isRiddle) {
      switch (widget.clue.riddleType) {
        case RiddleType.text:
          icon = Icons.text_fields;
          tooltip = 'Text-Rätsel';
          break;
        case RiddleType.multipleChoice:
          icon = Icons.radio_button_checked;
          tooltip = 'Multiple-Choice-Rätsel';
          break;
        case RiddleType.gps:
          icon = Icons.location_on;
          tooltip = 'GPS-Rätsel';
          break;
        case RiddleType.decision:
          icon = Icons.call_split;
          tooltip = 'Entscheidungs-Rätsel';
          break;
        
        case RiddleType.pathDirection:
          icon = Icons.alt_route;
          tooltip = 'Wegbeschreibung-Rätsel';
          break;
        case RiddleType.none:
          icon = Icons.info_outline;
          tooltip = 'Kein Rätsel';
          break;
        case RiddleType.riddle:
          icon = Icons.quiz; // Using a generic quiz icon for Rätsel
          tooltip = 'Rätsel';
          break;
        case RiddleType.gpsTrigger: // FIX
          icon = Icons.my_location;
          tooltip = 'Ort finden (GPS-Trigger)';
          break;
      }
    } else {
      switch (widget.clue.type) {
        case 'image':
          icon = Icons.image;
          tooltip = 'Bild-Station';
          break;
        case 'audio':
          icon = Icons.audiotrack;
          tooltip = 'Audio-Station';
          break;
        case 'video':
          icon = Icons.videocam;
          tooltip = 'Video-Station';
          break;
        default:
          icon = Icons.info_outline;
          tooltip = 'Standard-Station';
          break;
      }
    }

    return Tooltip(
      message: tooltip,
      child: Icon(icon, size: 16, color: color),
    );
  }

  Widget _buildCompactValidationWarnings() {
    final List<Widget> warnings = [];
    if (widget.isDeadEnd) {
      warnings.add(
        const Tooltip(
          message: 'Sackgasse! Diese Station führt nirgendwo hin.',
          child: Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent, size: 16),
        ),
      );
    }
    if (widget.isUnreachable) {
      warnings.add(
        Tooltip(
          message: 'Diese Station ist von keiner anderen erreichbar.',
          child: Icon(Icons.link_off, color: Colors.yellow.shade700, size: 16),
        ),
      );
    }
    if (warnings.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(left: 8.0),
      child: Row(children: warnings.map((w) => Padding(padding: const EdgeInsets.only(right: 4.0), child: w)).toList()),
    );
  }

  Future<String?> _showNextClueSelectionSheet(BuildContext context, String? currentCode) async {
    return showModalBottomSheet<String>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            final TextEditingController _filterController = TextEditingController();
            List<String> filteredCodes = widget.allClueCodes;

            _filterController.addListener(() {
              setModalState(() {
                filteredCodes = widget.allClueCodes
                    .where((code) => code.toLowerCase().contains(_filterController.text.toLowerCase()))
                    .toList();
              });
            });

            return SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextField(
                      controller: _filterController,
                      decoration: const InputDecoration(
                        labelText: 'Code filtern',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  ListTile(
                    title: const Text('Kein nächster Code', style: TextStyle(fontStyle: FontStyle.italic)),
                    trailing: currentCode == null ? const Icon(Icons.check, color: Colors.amber) : null,
                    onTap: () {
                      Navigator.pop(context, null); // Return null for no next code
                    },
                  ),
                  Expanded( // Use Expanded to make the ListView scrollable
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: filteredCodes.length,
                      itemBuilder: (context, index) {
                        final code = filteredCodes[index];
                        return ListTile(
                          title: Text(code),
                          trailing: currentCode == code ? const Icon(Icons.check, color: Colors.amber) : null,
                          onTap: () {
                            Navigator.pop(context, code);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPopupMenu() {
    return PopupMenuButton<String>(
      onSelected: (value) {
        switch (value) {
          case 'test':
            widget.onTest();
            break;
          case 'duplicate':
            widget.onDuplicate();
            break;
          case 'delete':
            widget.onDelete();
            break;
          case 'copy_code':
            Clipboard.setData(ClipboardData(text: widget.clue.code));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Code "${widget.clue.code}" kopiert.')),
            );
            break;
        }
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
        const PopupMenuItem<String>(
          value: 'test',
          child: Text('Testen'),
        ),
        const PopupMenuItem<String>(
          value: 'duplicate',
          child: Text('Duplizieren'),
        ),
        const PopupMenuItem<String>(
          value: 'copy_code',
          child: Text('Code kopieren'),
        ),
        const PopupMenuItem<String>(
          value: 'delete',
          child: Text('Löschen'),
        ),
      ],
    );
  }
}
