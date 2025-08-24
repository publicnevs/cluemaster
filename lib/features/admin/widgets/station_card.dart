// lib/features/admin/widgets/station_card.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/models/clue.dart';

/// A single card widget representing a station in the editor.
/// It displays key information and allows for quick actions.
/// This is now a StatefulWidget to manage the text controller and debounce saving.
class StationCard extends StatefulWidget {
  final Clue clue;
  final List<String> allClueCodes;
  final bool isDuplicateCode;
  final bool isDeadEnd;
  final bool isUnreachable;
  final Function(String) onNameChanged;
  final Function(String?) onNextClueChanged;
  final VoidCallback onEdit;
  final VoidCallback onDuplicate;
  final VoidCallback onDelete;

  const StationCard({
    super.key,
    required this.clue,
    required this.allClueCodes,
    required this.isDuplicateCode,
    required this.isDeadEnd,
    required this.isUnreachable,
    required this.onNameChanged,
    required this.onNextClueChanged,
    required this.onEdit,
    required this.onDuplicate,
    required this.onDelete,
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
    // Initialize the controller once and listen for changes.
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

  // If the parent widget rebuilds with a different clue name, update the controller.
  @override
  void didUpdateWidget(StationCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.clue.name != oldWidget.clue.name &&
        widget.clue.name != _nameController.text) {
      _nameController.text = widget.clue.name ?? '';
    }
  }

  /// Called on every keystroke, but only triggers a save after a delay.
  void _onNameControllerChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 750), () {
      if (mounted && _nameController.text != widget.clue.name) {
        // Only call the save callback after the user has stopped typing.
        widget.onNameChanged(_nameController.text);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: widget.isDuplicateCode ? Colors.redAccent : Colors.transparent,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCardHeader(context),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController, // Use the state's controller
              decoration: const InputDecoration(
                labelText: 'Stations-Name (optional)',
                hintText: 'z.B. Rätsel am Brunnen',
              ),
              // The listener on the controller now handles changes.
            ),
            const SizedBox(height: 16),
            if (!widget.clue.isFinalClue && widget.clue.riddleType != RiddleType.DECISION)
              DropdownButtonFormField<String>(
                value: widget.allClueCodes.contains(widget.clue.nextClueCode)
                    ? widget.clue.nextClueCode
                    : null,
                items: widget.allClueCodes.map((code) {
                  return DropdownMenuItem<String>(
                    value: code,
                    child: Text(code),
                  );
                }).toList(),
                onChanged: widget.onNextClueChanged,
                decoration: const InputDecoration(
                  labelText: 'Nächster Code',
                  hintText: 'Wähle die nächste Station',
                ),
              ),
            _buildValidationWarnings(),
            const Divider(height: 32),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildCardHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Code:',
              style: TextStyle(color: Colors.grey[400], fontSize: 12),
            ),
            SelectableText(
              widget.clue.code,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),
        IconButton(
          icon: const Icon(Icons.copy_outlined, color: Colors.grey),
          tooltip: 'Code kopieren',
          onPressed: () {
            Clipboard.setData(ClipboardData(text: widget.clue.code));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Code "${widget.clue.code}" kopiert.')),
            );
          },
        ),
      ],
    );
  }

  Widget _buildValidationWarnings() {
    if (!widget.isDuplicateCode && !widget.isDeadEnd && !widget.isUnreachable) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: Column(
        children: [
          if (widget.isDuplicateCode)
            _ValidationWarning(
              text: 'Dieser Code ist doppelt vergeben!',
              color: Colors.redAccent,
              icon: Icons.error_outline,
            ),
          if (widget.isDeadEnd)
            _ValidationWarning(
              text: 'Sackgasse! Diese Station führt nirgendwo hin.',
              color: Colors.orangeAccent,
              icon: Icons.warning_amber_rounded,
            ),
          if (widget.isUnreachable)
             _ValidationWarning(
              text: 'Diese Station ist von keiner anderen erreichbar.',
              color: Colors.yellow.shade700,
              icon: Icons.link_off,
            ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton.icon(
          icon: const Icon(Icons.copy_outlined),
          label: const Text('Duplizieren'),
          onPressed: widget.onDuplicate,
          style: TextButton.styleFrom(foregroundColor: Colors.white70),
        ),
        const SizedBox(width: 8),
        TextButton.icon(
          icon: const Icon(Icons.delete_outline),
          label: const Text('Löschen'),
          onPressed: widget.onDelete,
          style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: widget.onEdit,
          child: const Text('Bearbeiten'),
        ),
      ],
    );
  }
}

/// A small helper widget to display validation warnings consistently.
class _ValidationWarning extends StatelessWidget {
  final String text;
  final Color color;
  final IconData icon;

  const _ValidationWarning({
    required this.text,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: color, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
