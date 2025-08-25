// lib/features/admin/widgets/clue_riddle_section.dart

import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../data/models/clue.dart';
import '../../../data/models/item.dart';
import '../state/clue_editor_model.dart';

class ClueRiddleSection extends StatefulWidget {
  final ClueEditorModel model;
  final List<Item> availableItems;
  final bool isFetchingLocation;
  final VoidCallback onPickLocationOnMap;
  final VoidCallback onGetCurrentLocation;
  final VoidCallback onPickGpsBackgroundImage;
  final VoidCallback onGenerateAiImage;
  final bool allowRiddleSkips;
  final ValueChanged<bool?> onAllowRiddleSkipsChanged;

  const ClueRiddleSection({
    super.key,
    required this.model,
    required this.availableItems,
    required this.isFetchingLocation,
    required this.onPickLocationOnMap,
    required this.onGetCurrentLocation,
    required this.onPickGpsBackgroundImage,
    required this.onGenerateAiImage,
    required this.allowRiddleSkips,
    required this.onAllowRiddleSkipsChanged,
  });

  @override
  State<ClueRiddleSection> createState() => _ClueRiddleSectionState();
}

class _ClueRiddleSectionState extends State<ClueRiddleSection> {
  late TextEditingController _questionController;
  late TextEditingController _answerController;
  late TextEditingController _hint1Controller;
  late TextEditingController _hint2Controller;
  late TextEditingController _rewardTextController;
  late TextEditingController _latitudeController;
  late TextEditingController _longitudeController;
  late TextEditingController _radiusController;

  Timer? _debounce;
  
  // 1. KORREKTUR: Eine lokale Variable hinzufügen, die sich den Zustand merkt
  late bool _isRiddleActive;

  @override
  void initState() {
    super.initState();
    // 2. KORREKTUR: Initialisiere die neue Variable mit dem Zustand aus dem Model
    _isRiddleActive = widget.model.clue.isRiddle;
    _initializeControllers(widget.model.clue);
  }

  @override
  void didUpdateWidget(covariant ClueRiddleSection oldWidget) {
    super.didUpdateWidget(oldWidget);

    // 3. KORREKTUR (Empfohlen): Hält den lokalen Zustand synchron,
    // falls sich der Wert von außen ändert (z.B. durch Laden eines neuen Hinweises).
    if (widget.model.clue.isRiddle != _isRiddleActive) {
      setState(() {
        _isRiddleActive = widget.model.clue.isRiddle;
      });
    }

    if (widget.model.clue.latitude != oldWidget.model.clue.latitude ||
        widget.model.clue.longitude != oldWidget.model.clue.longitude ||
        widget.model.clue.radius != oldWidget.model.clue.radius) {
      _updateControllers(widget.model.clue);
    }
  }

  void _initializeControllers(Clue clue) {
    _questionController = TextEditingController(text: clue.question ?? '');
    _answerController = TextEditingController(text: clue.answer ?? '');
    _hint1Controller = TextEditingController(text: clue.hint1 ?? '');
    _hint2Controller = TextEditingController(text: clue.hint2 ?? '');
    _rewardTextController = TextEditingController(text: clue.rewardText ?? '');
    _latitudeController =
        TextEditingController(text: clue.latitude?.toString() ?? '');
    _longitudeController =
        TextEditingController(text: clue.longitude?.toString() ?? '');
    _radiusController =
        TextEditingController(text: clue.radius?.toString() ?? '20');
    _addListeners();
  }

  void _updateControllers(Clue clue) {
    if (_questionController.text != (clue.question ?? ''))
      _questionController.text = clue.question ?? '';
    if (_answerController.text != (clue.answer ?? ''))
      _answerController.text = clue.answer ?? '';
    if (_hint1Controller.text != (clue.hint1 ?? ''))
      _hint1Controller.text = clue.hint1 ?? '';
    if (_hint2Controller.text != (clue.hint2 ?? ''))
      _hint2Controller.text = clue.hint2 ?? '';
    if (_rewardTextController.text != (clue.rewardText ?? ''))
      _rewardTextController.text = clue.rewardText ?? '';
    if (_latitudeController.text != (clue.latitude?.toString() ?? '')) {
      _latitudeController.text = clue.latitude?.toString() ?? '';
    }
    if (_longitudeController.text != (clue.longitude?.toString() ?? '')) {
      _longitudeController.text = clue.longitude?.toString() ?? '';
    }
    if (_radiusController.text != (clue.radius?.toString() ?? '20')) {
      _radiusController.text = clue.radius?.toString() ?? '20';
    }
  }

  void _addListeners() {
    _questionController.addListener(() =>
        _updateModelWithDebounce({'question': _questionController.text}));
    _answerController.addListener(
        () => _updateModelWithDebounce({'answer': _answerController.text}));
    _hint1Controller.addListener(
        () => _updateModelWithDebounce({'hint1': _hint1Controller.text}));
    _hint2Controller.addListener(
        () => _updateModelWithDebounce({'hint2': _hint2Controller.text}));
    _rewardTextController.addListener(() =>
        _updateModelWithDebounce({'rewardText': _rewardTextController.text}));
    _latitudeController.addListener(() => _updateModelWithDebounce(
        {'latitude': double.tryParse(_latitudeController.text)}));
    _longitudeController.addListener(() => _updateModelWithDebounce(
        {'longitude': double.tryParse(_longitudeController.text)}));
    _radiusController.addListener(() => _updateModelWithDebounce(
        {'radius': double.tryParse(_radiusController.text)}));
  }

  void _updateModelWithDebounce(Map<String, dynamic> data) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      widget.model.updateRiddleData(data);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _questionController.dispose();
    _answerController.dispose();
    _hint1Controller.dispose();
    _hint2Controller.dispose();
    _rewardTextController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _radiusController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        Row(
          children: [
            Expanded(
              child: CheckboxListTile(
                title: const Text('Aktivieren'),
                // 4. KORREKTUR: Checkbox-Logik anpassen
                value: _isRiddleActive, // Nutzt jetzt die lokale Variable
                onChanged: (value) {
                  setState(() {
                    _isRiddleActive = value ?? false; // Schaltet den lokalen Zustand um
                  });
                  if (value == false) {
                    // Wenn deaktiviert, wird die Frage im Model gelöscht
                    widget.model.updateRiddleData({'question': null});
                  } else if (widget.model.clue.question == null ||
                      widget.model.clue.question!.isEmpty) {
                    // Beim Aktivieren wird ggf. ein Standardtext gesetzt
                    widget.model.updateRiddleData({'question': 'Neue Frage'});
                  }
                },
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                dense: true,
              ),
            ),
            Expanded(
              child: CheckboxListTile(
                title: const Text('Skipbar'),
                value: widget.allowRiddleSkips,
                onChanged: widget.onAllowRiddleSkipsChanged,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                dense: true,
              ),
            ),
          ],
        ),
        // 5. KORREKTUR: Die Anzeige des Formulars hängt jetzt von der lokalen Variable ab
        if (_isRiddleActive)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: _buildRiddleForm(context),
          ),
      ],
    );
  }

  Widget _buildRiddleForm(BuildContext context) {
    final clue = widget.model.clue;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, 'Rätsel-Details'),
        TextFormField(
          controller: _questionController,
          decoration: const InputDecoration(
              labelText: 'Aufgabenstellung / Frage',
              hintText: 'z.B. Folge der alten Piratenkarte!'),
          validator: (v) =>
              (v == null || v.isEmpty) ? 'Aufgabenstellung erforderlich' : null,
        ),
        const SizedBox(height: 16),
        TextFormField(
          readOnly: true,
          controller:
              TextEditingController(text: _getRiddleTypeName(clue.riddleType)),
          decoration: const InputDecoration(
            labelText: 'Art des Rätsels',
            suffixIcon: Icon(Icons.arrow_drop_down),
          ),
          onTap: () async {
            final selectedType =
                await _showRiddleTypeSelectionSheet(context, clue.riddleType);
            if (selectedType != null && selectedType != clue.riddleType) {
              widget.model.updateRiddleData({'riddleType': selectedType});
            }
          },
        ),
        const SizedBox(height: 16),
        if (clue.riddleType == RiddleType.PATH_DIRECTION)
          _buildPathDirectionRiddleFields(context)
        else if (clue.riddleType == RiddleType.GPS)
          _buildGpsRiddleFields(context)
        else if (clue.riddleType == RiddleType.DECISION)
          _buildDecisionRiddleFields(context)
        else
          _buildTextRiddleFields(context),
        const Divider(height: 40, thickness: 1),
        _buildSectionHeader(context, 'Belohnung bei Rätsel-Lösung'),
        _buildItemDropdown(
          label: 'Belohnungs-Item (optional)',
          hint: 'Spieler erhält dieses Item nach dem Lösen des Rätsels',
          currentValue: clue.rewardItemId,
          onChanged: (value) =>
              widget.model.updateRiddleData({'rewardItemId': value}),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _rewardTextController,
          decoration: const InputDecoration(
              labelText: 'Belohnungs-Text (optional)',
              hintText: 'z.B. Gut gemacht, Agent!'),
          maxLines: 3,
        ),
      ],
    );
  }

  Widget _buildGpsRiddleFields(BuildContext context) {
    return Column(
      children: [
        Center(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.map_outlined),
            label: const Text('Ort auf Karte auswählen'),
            onPressed: widget.onPickLocationOnMap,
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _latitudeController,
          decoration: const InputDecoration(labelText: 'Breitengrad (Latitude)'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (v) => (v == null || v.isEmpty || double.tryParse(v) == null)
              ? 'Breitengrad erforderlich'
              : null,
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _longitudeController,
          decoration: const InputDecoration(labelText: 'Längengrad (Longitude)'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (v) => (v == null || v.isEmpty || double.tryParse(v) == null)
              ? 'Längengrad erforderlich'
              : null,
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _radiusController,
          decoration: const InputDecoration(labelText: 'Radius in Metern'),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: (v) => (v == null || v.isEmpty || int.tryParse(v) == null)
              ? 'Radius erforderlich'
              : null,
        ),
        const SizedBox(height: 16),
        Center(
          child: widget.isFetchingLocation
              ? const CircularProgressIndicator()
              : OutlinedButton.icon(
                  icon: const Icon(Icons.my_location),
                  label: const Text('Aktuellen Standort eintragen'),
                  onPressed: widget.onGetCurrentLocation,
                ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Lat: ${widget.model.clue.latitude?.toStringAsFixed(6) ?? 'N/A'}, Lon: ${widget.model.clue.longitude?.toStringAsFixed(6) ?? 'N/A'}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  _updateControllers(widget.model.clue);
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: Size.zero,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                ),
                child: const Text('Übernehmen', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ),
        _buildGpsBackgroundSection(context),
      ],
    );
  }

  Widget _buildDecisionRiddleFields(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Entscheidungs-Optionen & Ziel-Codes',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        for (int i = 0; i < 4; i++) _buildDecisionOptionRow(i),
      ],
    );
  }

  Widget _buildDecisionOptionRow(int index) {
    final clue = widget.model.clue;
    final text = (clue.options?.length ?? 0) > index ? clue.options![index] : '';
    final code = (clue.decisionNextClueCodes?.length ?? 0) > index
        ? clue.decisionNextClueCodes![index]
        : '';
    final autoTrigger = (clue.decisionAutoTriggers?.length ?? 0) > index
        ? clue.decisionAutoTriggers![index]
        : true;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 2,
            child: TextFormField(
              initialValue: code,
              decoration: InputDecoration(labelText: 'Ziel-Code ${index + 1}'),
              onChanged: (value) {
                final codes = List<String>.from(
                    clue.decisionNextClueCodes ?? List.filled(4, ''));
                codes[index] = value;
                widget.model
                    .updateRiddleData({'decisionNextClueCodes': codes});
              },
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 3,
            child: TextFormField(
              initialValue: text,
              decoration:
                  InputDecoration(labelText: 'Text für Option ${index + 1}'),
              onChanged: (value) {
                final options =
                    List<String>.from(clue.options ?? List.filled(4, ''));
                options[index] = value;
                widget.model.updateRiddleData({'options': options});
              },
            ),
          ),
          Tooltip(
            message: 'Nächste Station automatisch starten',
            child: Checkbox(
              value: autoTrigger,
              onChanged: (value) {
                final triggers = List<bool>.from(
                    clue.decisionAutoTriggers ?? List.filled(4, true));
                triggers[index] = value ?? true;
                widget.model
                    .updateRiddleData({'decisionAutoTriggers': triggers});
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextRiddleFields(BuildContext context) {
    if (widget.model.clue.riddleType == RiddleType.MULTIPLE_CHOICE) {
      final clue = widget.model.clue;
      final options = List<String>.from(clue.options ?? []);
      while (options.length < 6) {
        options.add('');
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Optionen & Korrekte Antwort',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (int i = 0; i < 6; i++)
            RadioListTile<String>(
              contentPadding: EdgeInsets.zero,
              title: TextFormField(
                initialValue: options[i],
                decoration: InputDecoration(labelText: 'Option ${i + 1}'),
                onChanged: (value) {
                  final currentAnswer = widget.model.clue.answer;
                  if (currentAnswer == options[i]) {
                    widget.model.updateRiddleData({'answer': value});
                  }
                  options[i] = value;
                  widget.model.updateRiddleData({'options': options});
                },
              ),
              value: options[i],
              groupValue: clue.answer,
              onChanged: (value) {
                if (value != null && value.isNotEmpty) {
                  widget.model.updateRiddleData({'answer': value});
                }
              },
            ),
          const SizedBox(height: 16),
          _buildHintFields(context),
        ],
      );
    }

    return Column(
      children: [
        TextFormField(
          controller: _answerController,
          decoration: const InputDecoration(labelText: 'Korrekte Antwort'),
          validator: (v) =>
              (v == null || v.isEmpty) ? 'Antwort erforderlich' : null,
        ),
        const SizedBox(height: 16),
        _buildHintFields(context),
      ],
    );
  }

  Widget _buildHintFields(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, 'Gestaffelte Hilfe (Optional)'),
        TextFormField(
          controller: _hint1Controller,
          decoration: const InputDecoration(labelText: '1. Hilfe'),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _hint2Controller,
          decoration: const InputDecoration(labelText: 'Auflösung'),
        ),
      ],
    );
  }

  Widget _buildGpsBackgroundSection(BuildContext context) {
    final hasImage = widget.model.clue.backgroundImagePath != null &&
        widget.model.clue.backgroundImagePath!.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(top: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          Padding(
            padding: const EdgeInsets.only(top: 8.0, bottom: 12.0),
            child: Text("Hintergrundbild (optional)",
                style: Theme.of(context).textTheme.titleMedium),
          ),
          if (hasImage)
            Center(
              child: Column(
                children: [
                  ClipRRect(
                      borderRadius: BorderRadius.circular(8.0),
                      child: Image.file(
                          File(widget.model.clue.backgroundImagePath!),
                          height: 150,
                          width: double.infinity,
                          fit: BoxFit.cover)),
                  const SizedBox(height: 8),
                  TextButton.icon(
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.redAccent),
                      label: const Text('Bild entfernen',
                          style: TextStyle(color: Colors.redAccent)),
                      onPressed: () => widget.model
                          .updateRiddleData({'backgroundImagePath': null})),
                ],
              ),
            )
          else
            Center(
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                alignment: WrapAlignment.center,
                children: [
                  OutlinedButton.icon(
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: const Text('Galerie'),
                      onPressed: widget.onPickGpsBackgroundImage),
                  OutlinedButton.icon(
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('KI-Bild'),
                      onPressed: widget.onGenerateAiImage),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPathDirectionRiddleFields(BuildContext context) {
    const directions = [
      'Nord', 'Nordost', 'Ost', 'Südost',
      'Süd', 'Südwest', 'West', 'Nordwest'
    ];
    final pathSteps = widget.model.clue.pathSteps;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Schritte der Wegbeschreibung',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (pathSteps.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Center(child: Text('Füge den ersten Schritt hinzu.')),
          ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: pathSteps.length,
          itemBuilder: (context, index) {
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: DropdownButtonFormField<String>(
                        value: pathSteps[index].direction,
                        items: directions
                            .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            final newSteps = List<PathStep>.from(pathSteps);
                            newSteps[index] = PathStep(
                                direction: value,
                                distance: newSteps[index].distance);
                            widget.model
                                .updateRiddleData({'pathSteps': newSteps});
                          }
                        },
                        decoration:
                            const InputDecoration(labelText: 'Richtung'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        initialValue: pathSteps[index].distance.toString(),
                        onChanged: (value) {
                          final distance = int.tryParse(value) ?? 0;
                          final newSteps = List<PathStep>.from(pathSteps);
                          newSteps[index] = PathStep(
                              direction: newSteps[index].direction,
                              distance: distance);
                          widget.model
                              .updateRiddleData({'pathSteps': newSteps});
                        },
                        decoration:
                            const InputDecoration(labelText: 'Distanz (m)'),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.redAccent),
                      onPressed: () {
                        final newSteps = List<PathStep>.from(pathSteps)
                          ..removeAt(index);
                        widget.model.updateRiddleData({'pathSteps': newSteps});
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Center(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Schritt hinzufügen'),
            onPressed: () {
              final newSteps = List<PathStep>.from(pathSteps)
                ..add(PathStep(direction: 'Nord', distance: 10));
              widget.model.updateRiddleData({'pathSteps': newSteps});
            },
          ),
        ),
        _buildGpsBackgroundSection(context),
      ],
    );
  }

  String _getRiddleTypeName(RiddleType type) {
    switch (type) {
      case RiddleType.TEXT:
        return 'Text-Antwort';
      case RiddleType.MULTIPLE_CHOICE:
        return 'Multiple-Choice';
      case RiddleType.GPS:
        return 'GPS-Ort finden';
      case RiddleType.DECISION:
        return 'Entscheidung (Verzweigung)';
      case RiddleType.PATH_DIRECTION:
        return 'Wegbeschreibung (Schatzkarte)';
      default:
        return 'Unbekannt';
    }
  }

  Future<RiddleType?> _showRiddleTypeSelectionSheet(
      BuildContext context, RiddleType currentType) async {
    return showModalBottomSheet<RiddleType>(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: RiddleType.values.map((type) {
              return ListTile(
                title: Text(_getRiddleTypeName(type)),
                trailing: currentType == type
                    ? const Icon(Icons.check, color: Colors.amber)
                    : null,
                onTap: () {
                  Navigator.pop(context, type);
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) => Padding(
      padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
      child: Text(title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20)));

  Widget _buildItemDropdown(
          {required String label,
          required String hint,
          required String? currentValue,
          required ValueChanged<String?> onChanged}) =>
      DropdownButtonFormField<String>(
        value: widget.availableItems.any((i) => i.id == currentValue)
            ? currentValue
            : null,
        items: [
          const DropdownMenuItem<String>(
              value: null,
              child: Text('Kein Item',
                  style: TextStyle(fontStyle: FontStyle.italic))),
          ...widget.availableItems
              .map((item) =>
                  DropdownMenuItem<String>(value: item.id, child: Text(item.name)))
        ],
        onChanged: onChanged,
        decoration: InputDecoration(labelText: label, hintText: hint),
      );
}