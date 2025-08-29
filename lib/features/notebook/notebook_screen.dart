// lib/features/notebook/notebook_screen.dart

import 'package:flutter/material.dart';
import '../../data/models/hunt_progress.dart';

class NotebookScreen extends StatelessWidget {
  final HuntProgress huntProgress;

  const NotebookScreen({super.key, required this.huntProgress});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notizbuch'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Text(
            huntProgress.notebookContent.isEmpty
                ? 'Dein Notizbuch ist noch leer.'
                : huntProgress.notebookContent,
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ),
    );
  }
}
