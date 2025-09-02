import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/clue.dart';
import '../../data/models/hunt.dart';
import 'state/clue_editor_model.dart';
import 'widgets/station_editor_panel.dart';
import 'clue_test_screen.dart';
import '../shared/widgets/app_button.dart';

// Dies ist der seitenbasierte Editor für mobile Geräte.
// Er dient als "Host" oder "Scaffold" für unser wiederverwendbares StationEditorPanel.
class AdminEditorScreen extends StatelessWidget {
  final Hunt hunt;
  final String? codeToEdit;
  final List<String> existingCodes;

  const AdminEditorScreen({
    super.key,
    required this.hunt,
    this.codeToEdit,
    required this.existingCodes,
  });
  
  void _save(BuildContext context) {
    // Wir können das Model hier auslesen, da die Aktion außerhalb des Panel-Builds stattfindet
    final clueEditorModel = context.read<ClueEditorModel>();
    final updatedClue = clueEditorModel.clue;
    Navigator.pop(context, {updatedClue.code: updatedClue});
  }

  void _testClue(BuildContext context) {
    final clueEditorModel = context.read<ClueEditorModel>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ClueTestScreen(
          hunt: hunt,
          clue: clueEditorModel.clue,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(codeToEdit != null ? 'Stationseditor' : 'Neue Station'),
        actions: [
          AppButton(
            onPressed: () => _testClue(context),
            variant: AppButtonVariant.tertiary,
            tooltip: 'Station testen',
            size: AppButtonSize.small,
            child: const Icon(Icons.play_arrow),
          ),
          AppButton(
            onPressed: () => _save(context),
            variant: AppButtonVariant.tertiary,
            tooltip: 'Speichern',
            size: AppButtonSize.small,
            child: const Icon(Icons.save),
          ),
        ],
      ),
      // Hier verwenden wir das Panel wieder, das wir für den Desktop gebaut haben!
      // Die notwendigen Provider werden bereits von der aufrufenden Ansicht (StationsTabView) bereitgestellt.
      body: StationEditorPanel(
          clue: context.watch<ClueEditorModel>().clue,
          hunt: hunt,
        ),
    );
  }
}
