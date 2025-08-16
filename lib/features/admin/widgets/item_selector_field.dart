// lib/features/admin/widgets/item_selector_field.dart
// Reusable Dropdown für Item-Auswahl (Hunt-Items + Globale Items)
// - verändert KEINE final-Felder im Model
// - liefert nur die ausgewählte Item-ID via onChanged nach oben

import 'package:flutter/material.dart';

import '../../../core/services/clue_service.dart';
import '../../../data/models/hunt.dart';
import '../../../data/models/item.dart';

class ItemSelectorField extends StatefulWidget {
  final Hunt hunt;
  final String label;
  final String? value; // aktuell ausgewählte Item-ID
  final ValueChanged<String?> onChanged; // Callback nach oben
  final bool allowNone;
  final String noneText;

  const ItemSelectorField({
    super.key,
    required this.hunt,
    required this.label,
    required this.value,
    required this.onChanged,
    this.allowNone = true,
    this.noneText = '— keines —',
  });

  @override
  State<ItemSelectorField> createState() => _ItemSelectorFieldState();
}

class _ItemSelectorFieldState extends State<ItemSelectorField> {
  final _clueService = ClueService();
  List<Item> _globals = [];
  bool _loading = true;

  static const String _noneValue = '__NONE__';

  @override
  void initState() {
    super.initState();
    _loadGlobals();
  }

  Future<void> _loadGlobals() async {
    try {
      final items = await _clueService.loadGlobalItems();
      if (!mounted) return;
      setState(() {
        _globals = items;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  List<Item> _allItemsSorted() {
    final huntItems = widget.hunt.items.values.toList();
    final all = <Item>[...huntItems, ..._globals]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return all;
  }

  bool _isHuntItem(String id) => widget.hunt.items.containsKey(id);

  String _displayName(Item it) => _isHuntItem(it.id) ? it.name : '${it.name}  [Global]';

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8.0),
        child: LinearProgressIndicator(minHeight: 2),
      );
    }

    final all = _allItemsSorted();

    // Aktueller Wert (Dropdown kann kein echtes null-Item haben → map auf _noneValue)
    final String? current = (widget.value == null || widget.value!.isEmpty)
        ? (widget.allowNone ? _noneValue : null)
        : widget.value;

    return InputDecorator(
      decoration: InputDecoration(
        labelText: widget.label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: current,
          items: <DropdownMenuItem<String>>[
            if (widget.allowNone)
              DropdownMenuItem<String>(
                value: _noneValue,
                child: Text(widget.noneText),
              ),
            ...all.map(
              (it) => DropdownMenuItem<String>(
                value: it.id,
                child: Text(_displayName(it)),
              ),
            ),
          ],
          onChanged: (val) {
            if (val == _noneValue) {
              widget.onChanged(null);
            } else {
              widget.onChanged(val);
            }
          },
        ),
      ),
    );
  }
}
