// lib/features/home/home_screen.dart

import 'package:flutter/material.dart';
import '../../core/services/clue_service.dart';
import '../../data/models/clue.dart';
import '../clue/clue_detail_screen.dart';
import '../clue/clue_list_screen.dart';
import '../admin/admin_login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _codeController = TextEditingController();
  final ClueService _clueService = ClueService();
  Map<String, Clue> _clues = {};
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _loadClues();
  }

  Future<void> _loadClues() async {
    final loaded = await _clueService.loadClues();
    // Schlüssel in Uppercase speichern für case-insensitive Lookup
    final normalized = <String, Clue>{};
    loaded.forEach((key, clue) {
      normalized[key.toUpperCase()] = clue;
    });
    setState(() => _clues = normalized);
  }

  void _submitCode() {
    // 1) Nur Buchstaben und Zahlen, alles andere wegfiltern
    final raw = _codeController.text;
    final sanitized = raw.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
    final inputCode = sanitized.toUpperCase();

    if (_clues.containsKey(inputCode)) {
      final clue = _clues[inputCode]!;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ClueDetailScreen(clue: clue),
        ),
      );
      _codeController.clear();
      setState(() => _errorText = null);
    } else {
      setState(() {
        _errorText = 'Ungültiger Code';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ClueMaster'),
        actions: [
          IconButton(
            icon: const Icon(Icons.list),
            tooltip: 'Alle Hinweise',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ClueListScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.admin_panel_settings),
            tooltip: 'Admin',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Gib deinen Code ein:',
                style: TextStyle(fontSize: 20),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _codeController,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  hintText: 'z. B. codeA',
                  errorText: _errorText,
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => _codeController.clear(),
                  ),
                ),
                onSubmitted: (_) => _submitCode(),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitCode,
                child: const Text('Los!'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }
}
