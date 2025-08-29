// lib/features/admin/dev_checklist_screen.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DevChecklistScreen extends StatefulWidget {
  const DevChecklistScreen({super.key});

  @override
  State<DevChecklistScreen> createState() => _DevChecklistScreenState();
}

class _DevChecklistScreenState extends State<DevChecklistScreen> {
  List<Map<String, dynamic>> _checklistSections = [];
  final Map<String, bool> _checkedState = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadChecklist();
  }

  Future<void> _loadChecklist() async {
    try {
      final jsonString = await rootBundle.loadString('assets/dev_checklist.json');
      final List<dynamic> jsonList = json.decode(jsonString);
      
      if (mounted) {
        setState(() {
          _checklistSections = List<Map<String, dynamic>>.from(jsonList);
          // Initialize all checkboxes to false
          for (var section in _checklistSections) {
            for (var task in section['tasks']) {
              _checkedState[task] = false;
            }
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading checklist: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Entwickler-Checkliste'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: _checklistSections.length,
              itemBuilder: (context, index) {
                final section = _checklistSections[index];
                final String title = section['section_title'] ?? 'Unnamed Section';
                final List<dynamic> tasks = section['tasks'] ?? [];

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const Divider(height: 20),
                        ...tasks.map((task) {
                          final taskString = task.toString();
                          return CheckboxListTile(
                            title: Text(taskString),
                            value: _checkedState[taskString] ?? false,
                            onChanged: (bool? value) {
                              setState(() {
                                _checkedState[taskString] = value ?? false;
                              });
                            },
                            controlAffinity: ListTileControlAffinity.leading,
                            contentPadding: EdgeInsets.zero,
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
