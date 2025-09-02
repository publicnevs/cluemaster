import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/models/clue.dart';
import '../../../data/models/hunt.dart';
import '../../../data/repositories/hunt_repository.dart';
import '../state/clue_editor_model.dart';
import '../state/hunt_provider.dart';
// Temporär auskommentiert, da wir die Widgets noch nicht refactored haben
// import 'clue_content_section.dart';
// import 'clue_logic_section.dart';
// import 'clue_riddle_section.dart';

class StationEditorPanel extends StatefulWidget {
  final Clue clue;
  final Hunt hunt;

  const StationEditorPanel({
    super.key,
    required this.clue,
    required this.hunt,
  });

  @override
  State<StationEditorPanel> createState() => _StationEditorPanelState();
}

class _StationEditorPanelState extends State<StationEditorPanel> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void didUpdateWidget(covariant StationEditorPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.clue.code != oldWidget.clue.code) {
      Provider.of<ClueEditorModel>(context, listen: false).initialize(widget.clue);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final clueEditorModel = context.watch<ClueEditorModel>();
    final huntProvider = context.watch<HuntProvider>();
    final allItems = HuntRepository.defaultGlobalItems + huntProvider.hunt.items.values.toList();

    return Column(
      children: [
        TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.wysiwyg_outlined, size: 20), text: 'Inhalt'),
            Tab(icon: Icon(Icons.extension_outlined, size: 20), text: 'Rätsel'),
            Tab(icon: Icon(Icons.alt_route_outlined, size: 20), text: 'Logik'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              // HINWEIS: Sobald wir die echten Sektionen extrahiert haben,
              // ersetzen wir diese Platzhalter.
              Center(child: Text("Inhalts-Editor für: ${clueEditorModel.clue.code}")),
              Center(child: Text("Rätsel-Editor für: ${clueEditorModel.clue.code}")),
              Center(child: Text("Logik-Editor für: ${clueEditorModel.clue.code}")),
            ],
          ),
        ),
      ],
    );
  }
}

