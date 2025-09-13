// lib/features/admin/library/dependency_resolution_dialog.dart

import 'package:clue_master/data/models/item.dart';
import 'package:flutter/material.dart';

/// Das Ergebnis des Dialogs.
/// Enthält eine Map, die fehlende Item-IDs auf existierende IDs oder auf `null` (für "neu erstellen") mappt.
class DependencyResolutionResult {
  final Map<String, String?> resolutions;
  DependencyResolutionResult(this.resolutions);
}

class DependencyResolutionDialog extends StatefulWidget {
  final List<String> missingItemIds;
  final List<Item> existingItems;

  const DependencyResolutionDialog({
    super.key,
    required this.missingItemIds,
    required this.existingItems,
  });

  @override
  State<DependencyResolutionDialog> createState() =>
      _DependencyResolutionDialogState();
}

class _DependencyResolutionDialogState
    extends State<DependencyResolutionDialog> {
  late Map<String, String?> _selectedResolutions;

  @override
  void initState() {
    super.initState();
    // Initialisiert jede fehlende ID mit der Standard-Aktion "neu erstellen" (null).
    _selectedResolutions = {
      for (var id in widget.missingItemIds) id: null
    };
  }

  void _confirmAndClose() {
    Navigator.of(context)
        .pop(DependencyResolutionResult(_selectedResolutions));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Item-Konflikt entdeckt'),
      content: SingleChildScrollView(
        child: ListBody(
          children: <Widget>[
            const Text(
                'Der importierte Baustein benötigt Items, die in dieser Mission nicht existieren. Bitte wähle eine Aktion für jedes fehlende Item:'),
            const SizedBox(height: 16),
            ...widget.missingItemIds.map((missingId) {
              return _buildResolutionRow(missingId);
            }).toList(),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          child: const Text('Abbrechen'),
          onPressed: () => Navigator.of(context).pop(),
        ),
        FilledButton(
          child: const Text('Import fortsetzen'),
          onPressed: _confirmAndClose,
        ),
      ],
    );
  }

  Widget _buildResolutionRow(String missingId) {
    // Erstellt die Dropdown-Liste der verfügbaren Aktionen.
    final dropdownItems = [
      const DropdownMenuItem<String?>(
        value: null, // null repräsentiert "neu erstellen"
        child: Text('Neues Platzhalter-Item erstellen'),
      ),
      ...widget.existingItems.map((item) {
        return DropdownMenuItem<String?>(
          value: item.id,
          child: Text('Existierendes Item verwenden: "${item.name}"'),
        );
      })
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Fehlendes Item: "$missingId"',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          DropdownButtonFormField<String?>(
            value: _selectedResolutions[missingId],
            items: dropdownItems,
            onChanged: (newValue) {
              setState(() {
                _selectedResolutions[missingId] = newValue;
              });
            },
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12),
            ),
          ),
        ],
      ),
    );
  }
}
