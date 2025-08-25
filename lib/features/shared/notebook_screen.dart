// lib/features/shared/notebook_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';
import '../../data/models/hunt_progress.dart';
import '../../data/repositories/hunt_repository.dart';

class NotebookScreen extends StatefulWidget {
  final HuntProgress huntProgress;

  const NotebookScreen({super.key, required this.huntProgress});

  @override
  State<NotebookScreen> createState() => _NotebookScreenState();
}

class _NotebookScreenState extends State<NotebookScreen> {
  final _textController = TextEditingController();
  final _huntRepository = HuntRepository();
  Timer? _debounce;
  late ValueNotifier<bool> _isSavingNotifier; // Declare as a field here

  @override
  void initState() {
    super.initState();
    _textController.text = widget.huntProgress.notebookContent;
    _textController.addListener(_onTextChanged);
    _isSavingNotifier = ValueNotifier<bool>(false); // Initialize here
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    _isSavingNotifier.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _isSavingNotifier.value = true; // Indicate saving has started
    _debounce = Timer(const Duration(milliseconds: 1500), () {
      _saveNote();
    });
  }

  Future<void> _saveNote() async {
    if (!mounted) return;

    widget.huntProgress.notebookContent = _textController.text;

    final allProgress = await _huntRepository.loadOngoingProgress();
    allProgress[widget.huntProgress.huntName] = widget.huntProgress;
    await _huntRepository.saveOngoingProgress(allProgress);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notiz gespeichert.'),
          duration: Duration(seconds: 1),
          backgroundColor: Colors.green,
        ),
      );
      _isSavingNotifier.value = false; // Indicate saving has finished
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ValueListenableBuilder<bool>(
          valueListenable: _isSavingNotifier,
          builder: (context, isSaving, child) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Mein Notizbuch'),
                if (isSaving) ...[
                  const SizedBox(width: 8),
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: TextField(
          controller: _textController,
          maxLines: null,
          expands: true,
          decoration: const InputDecoration(
            hintText: 'Hier kannst du deine Gedanken und Hinweise notieren...',
            border: InputBorder.none,
          ),
          style: const TextStyle(fontSize: 16, height: 1.5),
        ),
      ),
    );
  }
}