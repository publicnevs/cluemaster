// lib/features/admin/widgets/clue_riddle_section.dart

import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart'; // NEUER IMPORT
import '../../../data/models/clue.dart';
import '../../../data/models/item.dart';
import '../state/clue_editor_model.dart';
import 'map_picker_screen.dart'; 
import 'package:clue_master/utils/uri_path_helper.dart';

class _PathStepData {
  bool isActive;
  String direction;
  TextEditingController distanceController;

  _PathStepData({this.isActive = false, this.direction = 'Nord', String initialDistance = '10'})
      : distanceController = TextEditingController(text: initialDistance);

  void dispose() {
    distanceController.dispose();
  }
}

class ClueRiddleSection extends StatefulWidget {
  final ClueEditorModel model;
  final List<Item> availableItems;
  final VoidCallback onPickGpsBackgroundImage;
  final VoidCallback onGenerateAiImage;
  final bool allowRiddleSkips;
  final ValueChanged<bool?> onAllowRiddleSkipsChanged;

  const ClueRiddleSection({
    super.key,
    required this.model,
    required this.availableItems,
    required this.onPickGpsBackgroundImage,
    required this.onGenerateAiImage,
    required this.allowRiddleSkips,
    required this.onAllowRiddleSkipsChanged,
  });

  @override
  State<ClueRiddleSection> createState() => ClueRiddleSectionState();
}

class ClueRiddleSectionState extends State<ClueRiddleSection> {
  late TextEditingController _questionController;
  late TextEditingController _answerController;
  late TextEditingController _rewardTextController;

  Timer? _debounce;
  final List<_PathStepData> _pathStepDataList = [];

  @override
  void initState() {
    super.initState();
    _initializeControllers(widget.model.clue);
    _initializePathStepData(widget.model.clue.pathSteps);
    widget.model.addListener(_onModelChanged);
  }

  @override
  void didUpdateWidget(covariant ClueRiddleSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.model != oldWidget.model) {
      oldWidget.model.removeListener(_onModelChanged);
      widget.model.addListener(_onModelChanged);
    }
    if (widget.model.clue != oldWidget.model.clue) {
      _updateControllers(widget.model.clue);
      _initializePathStepData(widget.model.clue.pathSteps);
    }
  }

  void _initializeControllers(Clue clue) {
    _questionController = TextEditingController(text: clue.question ?? '');
    _answerController = TextEditingController(text: clue.answer ?? '');
    _rewardTextController = TextEditingController(text: clue.rewardText ?? '');
    _addListeners();
  }

  void _initializePathStepData(List<PathStep> pathSteps) {
    for (var data in _pathStepDataList) {
      data.dispose();
    }
    _pathStepDataList.clear();

    for (int i = 0; i < 4; i++) {
      if (i < pathSteps.length) {
        final step = pathSteps[i];
        _pathStepDataList.add(_PathStepData(
          isActive: true,
          direction: step.direction,
          initialDistance: step.distance.toString(),
        ));
      } else {
        _pathStepDataList.add(_PathStepData());
      }
    }

    for (var data in _pathStepDataList) {
      data.distanceController.addListener(_onPathStepDataChanged);
    }
  }

  void _updateControllers(Clue clue) {
    if (_questionController.text != (clue.question ?? '')) {
      _questionController.text = clue.question ?? '';
    }
    if (_answerController.text != (clue.answer ?? '')) {
      _answerController.text = clue.answer ?? '';
    }
    if (_rewardTextController.text != (clue.rewardText ?? '')) {
      _rewardTextController.text = clue.rewardText ?? '';
    }
  }

  void _onRiddleDataChanged(Map<String, dynamic> data) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      widget.model.updateRiddleData(data);
    });
  }

  void _onPathStepDataChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _updatePathStepsInModel();
    });
  }

  void _updatePathStepsInModel() {
    final newPathSteps = _pathStepDataList
        .where((data) => data.isActive)
        .map((data) => PathStep(
              direction: data.direction,
              distance: int.tryParse(data.distanceController.text) ?? 0,
            ))
        .toList();
    _onRiddleDataChanged({'pathSteps': newPathSteps.map((s) => s.toJson()).toList()});
  }

  void _addListeners() {
    _questionController.addListener(() => _onRiddleDataChanged(
        {'question': _questionController.text.trim().isEmpty ? null : _questionController.text.trim()}));
    _answerController.addListener(
        () => _onRiddleDataChanged({'answer': _answerController.text}));
    _rewardTextController.addListener(() =>
        _onRiddleDataChanged({'rewardText': _rewardTextController.text}));
  }
  
  void _onModelChanged() {
    if (mounted) {
      setState(() {
        _updateControllers(widget.model.clue);
      });
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _questionController.dispose();
    _answerController.dispose();
    _rewardTextController.dispose();
    for (var data in _pathStepDataList) {
      data.dispose();
    }
    widget.model.removeListener(_onModelChanged);
    super.dispose();
  }
  
  // NEUE METHODE ZUM ÖFFNEN DES MAP PICKERS
  Future<void> _openMapPicker() async {
    final clue = widget.model.clue;
    final result = await showDialog<MapPickerResult>(
      context: context,
      builder: (_) => Dialog(
        child: SizedBox(
          width: MediaQuery.of(context).size.width * 0.7,
          height: MediaQuery.of(context).size.height * 0.8,
          child: MapPickerScreen(
            initialPoint: clue.latitude != null && clue.longitude != null
                ? LatLng(clue.latitude!, clue.longitude!)
                : null,
            initialRadius: clue.radius,
          ),
        ),
      ),
    );

    if (result != null) {
      widget.model.updateLocation(latitude: result.point.latitude, longitude: result.point.longitude);
      if (result.radius != null) {
        widget.model.updateRiddleData({'radius': result.radius});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildRiddleForm(context),
        ],
      ),
    );
  }

  Widget _buildRiddleForm(BuildContext context) {
    final clue = widget.model.clue;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
              final Map<String, dynamic> updates = {'riddleType': selectedType};
              if (selectedType == RiddleType.gpsTrigger) {
                updates['transitionType'] = TransitionType.geoAnimatedInput;
              }
              widget.model.updateRiddleData(updates);
            }
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _questionController,
          decoration: const InputDecoration(
              labelText: 'Aufgabenstellung / Frage',
              hintText: 'Leer lassen für eine normale Station ohne Rätsel'),
        ),
        const SizedBox(height: 16),
        if (clue.riddleType != RiddleType.none)
          Column(
            children: [
              if (clue.riddleType == RiddleType.pathDirection)
                _buildPathDirectionRiddleFields(context)
              else if (clue.riddleType == RiddleType.gps)
                _buildGpsRiddleFields(context, clue)
              else if (clue.riddleType == RiddleType.gpsTrigger)
                _buildGpsTriggerFields(context)
              else if (clue.riddleType == RiddleType.decision)
                _buildDecisionRiddleFields(context)
              else if (clue.riddleType == RiddleType.riddle)
                _buildRiddleContentFields(context)
              else
                _buildTextualRiddleWidget(context, isMultipleChoice: false),
              const Divider(height: 40, thickness: 1),
            ],
          ),
        CheckboxListTile(
          title: const Text('Rätsel überspringbar?'),
          value: widget.model.clue.allowRiddleSkip,
          onChanged: (value) {
            widget.model.updateRiddleData({'allowRiddleSkip': value ?? false});
          },
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }

  // VOLLSTÄNDIG ÜBERARBEITET
  Widget _buildGpsTriggerFields(BuildContext context) {
    final clue = widget.model.clue;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Ziel-Position & Radius', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                key: ValueKey('lat-trigger-${clue.code}'),
                initialValue: clue.latitude?.toString() ?? '',
                decoration: const InputDecoration(labelText: 'Breitengrad'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                onChanged: (val) {
                  final lat = double.tryParse(val);
                  if (lat != null) widget.model.updateLocation(latitude: lat);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                key: ValueKey('lon-trigger-${clue.code}'),
                initialValue: clue.longitude?.toString() ?? '',
                decoration: const InputDecoration(labelText: 'Längengrad'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                onChanged: (val) {
                  final lon = double.tryParse(val);
                  if (lon != null) widget.model.updateLocation(longitude: lon);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                key: ValueKey('rad-trigger-${clue.code}'),
                initialValue: clue.radius?.toString() ?? '20',
                decoration: const InputDecoration(labelText: 'Radius (m)'),
                keyboardType: TextInputType.number,
                onChanged: (val) {
                  final rad = double.tryParse(val);
                  if (rad != null) widget.model.updateRiddleData({'radius': rad});
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          icon: const Icon(Icons.map_outlined),
          label: const Text('Ort auf Karte auswählen'),
          onPressed: _openMapPicker,
        ),
        const SizedBox(height: 16),
        Text(
          'Stelle sicher, dass im "Logik"-Tab ein "Nächster Code" und eine "Geo-gesteuerte" Übergangsart festgelegt sind.',
          style: Theme.of(context).textTheme.bodySmall,
        )
      ],
    );
  }

  // VOLLSTÄNDIG ÜBERARBEITET
  Widget _buildGpsRiddleFields(BuildContext context, Clue clue) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Ziel-Position', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                key: ValueKey('lat-${clue.code}'),
                initialValue: clue.latitude?.toString() ?? '',
                decoration: const InputDecoration(labelText: 'Breitengrad'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                onChanged: (val) {
                  final lat = double.tryParse(val);
                  if (lat != null) {
                    widget.model.updateLocation(latitude: lat);
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                key: ValueKey('lon-${clue.code}'),
                initialValue: clue.longitude?.toString() ?? '',
                decoration: const InputDecoration(labelText: 'Längengrad'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                onChanged: (val) {
                  final lon = double.tryParse(val);
                  if (lon != null) {
                    widget.model.updateLocation(longitude: lon);
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          icon: const Icon(Icons.map_outlined),
          label: const Text('Ort auf Karte auswählen'),
          onPressed: _openMapPicker,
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

  Widget _buildTransitionDropdown({
    required TransitionType value,
    required void Function(TransitionType?)? onChanged,
    required List<DropdownMenuItem<TransitionType>> items,
  }) {
    return DropdownButtonFormField<TransitionType>(
      value: value,
      items: items,
      onChanged: onChanged,
      decoration: const InputDecoration(
        isDense: true,
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
    );
  }

  Widget _buildDecisionOptionRow(int index) {
    final clue = widget.model.clue;
    final text = (clue.options?.length ?? 0) > index ? clue.options![index] : '';
    final code = (clue.decisionNextClueCodes?.length ?? 0) > index
        ? clue.decisionNextClueCodes![index]
        : '';
    final transition = (clue.decisionTransitions.length > index)
        ? clue.decisionTransitions[index]
        : TransitionType.animatedInput;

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
                _onRiddleDataChanged({'decisionNextClueCodes': codes});
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: TextFormField(
              initialValue: text,
              decoration:
                  InputDecoration(labelText: 'Text für Option ${index + 1}'),
              onChanged: (value) {
                final options = List<String>.from(clue.options ?? List.filled(4, ''));
                options[index] = value;
                _onRiddleDataChanged({'options': options});
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: _buildTransitionDropdown(
              value: transition,
              onChanged: (type) {
                 if (type != null) {
                    final transitions = List<TransitionType>.from(clue.decisionTransitions);
                    while (transitions.length <= index) {
                      transitions.add(TransitionType.animatedInput);
                    }
                    transitions[index] = type;
                    _onRiddleDataChanged({'decisionTransitions': transitions});
                 }
              },
              items: const [
                 DropdownMenuItem(value: TransitionType.directJump, child: Text("Direkt")),
                 DropdownMenuItem(value: TransitionType.manual, child: Text("Manuell")),
                 DropdownMenuItem(value: TransitionType.animatedInput, child: Text("Animiert")),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextualRiddleWidget(BuildContext context, {required bool isMultipleChoice}) {
    if (widget.model.clue.riddleType == RiddleType.multipleChoice) {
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
                    _onRiddleDataChanged({'answer': value});
                  }
                  options[i] = value;
                  _onRiddleDataChanged({'options': options});
                },
              ),
              value: options[i],
              groupValue: clue.answer,
              onChanged: (value) {
                if (value != null && value.isNotEmpty) {
                  _onRiddleDataChanged({'answer': value});
                }
              },
            ),
        ],
      );
    }

    return Column(
      children: [
        TextFormField(
          controller: _answerController,
          decoration: const InputDecoration(labelText: 'Korrekte Antwort'),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _rewardTextController,
          decoration: const InputDecoration(labelText: 'Belohnungstext (optional)'),
          minLines: 2,
          maxLines: 5,
        ),
      ],
    );
  }
  
  Widget _buildPathDirectionRiddleFields(BuildContext context) {
    const directions = [
      'Nord', 'Nordost', 'Ost', 'Südost',
      'Süd', 'Südwest', 'West', 'Nordwest'
    ];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Schritte der Wegbeschreibung',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _pathStepDataList.length,
          itemBuilder: (context, index) {
            final stepData = _pathStepDataList[index];
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Checkbox(
                      value: stepData.isActive,
                      onChanged: (value) {
                        setState(() {
                          stepData.isActive = value ?? false;
                          _updatePathStepsInModel();
                        });
                      },
                    ),
                    Expanded(
                      flex: 3,
                      child: DropdownButtonFormField<String>(
                        value: stepData.direction,
                        items: directions
                            .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                            .toList(),
                        onChanged: !stepData.isActive ? null : (value) {
                          if (value != null) {
                            setState(() {
                              stepData.direction = value;
                              _updatePathStepsInModel();
                            });
                          }
                        },
                        decoration: const InputDecoration(labelText: 'Richtung'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: stepData.distanceController,
                        enabled: stepData.isActive,
                        decoration: const InputDecoration(labelText: 'Distanz (m)'),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        _buildGpsBackgroundSection(context),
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
                          File(uriToCorrectFilePath(widget.model.clue.backgroundImagePath!)),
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

  String _getRiddleTypeName(RiddleType type) {
    switch (type) {
      case RiddleType.none:
        return 'Kein Rätsel';
      case RiddleType.text:
        return 'Text-Antwort';
      case RiddleType.multipleChoice:
        return 'Multiple-Choice';
      case RiddleType.gps:
        return 'GPS-Ort finden';
      case RiddleType.decision:
        return 'Entscheidung (Verzweigung)';
      case RiddleType.pathDirection:
        return 'Wegbeschreibung (Schatzkarte)';
      case RiddleType.riddle:
        return 'Rätsel';
      case RiddleType.gpsTrigger:
        return 'Ort finden (GPS-Trigger)';
    }
  }

  Widget _buildRiddleContentFields(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _questionController,
          decoration: const InputDecoration(
            labelText: 'Rätseltext',
            hintText: 'Gib hier den Rätseltext ein.',
          ),
          minLines: 3,
          maxLines: 10,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _answerController,
          decoration: const InputDecoration(labelText: 'Korrekte Antwort'),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _rewardTextController,
          decoration: const InputDecoration(labelText: 'Belohnungstext (optional)'),
          minLines: 2,
          maxLines: 5,
        ),
      ],
    );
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
}