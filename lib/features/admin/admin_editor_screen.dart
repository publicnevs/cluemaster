// lib/features/admin/admin_editor_screen.dart

import 'dart:io';
import 'package:clue_master/data/models/hunt.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';

import 'package:clue_master/core/services/clue_service.dart';
import 'package:clue_master/data/models/clue.dart';
import 'package:clue_master/data/models/item.dart';
import 'widgets/clue_content_section.dart';
import 'widgets/clue_riddle_section.dart';
import 'widgets/map_picker_screen.dart';

class AdminEditorScreen extends StatefulWidget {
  final Hunt hunt;
  final String? codeToEdit;
  final Clue? existingClue;
  final List<String> existingCodes;

  const AdminEditorScreen({
    super.key,
    required this.hunt,
    this.codeToEdit,
    this.existingClue,
    required this.existingCodes,
  });

  @override
  State<AdminEditorScreen> createState() => _AdminEditorScreenState();
}

class _AdminEditorScreenState extends State<AdminEditorScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();
  final _uuid = const Uuid();
  final _clueService = ClueService();

  final FlutterSoundRecorder _audioRecorder = FlutterSoundRecorder();
  bool _isRecorderInitialized = false;
  bool _isRecording = false;

  List<Item> _allItems = [];
  bool _isLoadingItems = true;

  late TabController _tabController;

  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _nextClueCodeController = TextEditingController();
  bool _autoTriggerNextClue = false;
  bool _skipCodeEntryScreen = false;
  String _type = 'text';
  final _contentController = TextEditingController();
  final _descriptionController = TextEditingController();
  ImageEffect _imageEffect = ImageEffect.NONE;
  TextEffect _textEffect = TextEffect.NONE;
  bool _isRiddle = false;
  RiddleType _riddleType = RiddleType.TEXT;
  final _questionController = TextEditingController();
  final _answerController = TextEditingController();
  final _patternAnswerController = TextEditingController();
  final _option1Controller = TextEditingController();
  final _option2Controller = TextEditingController();
  final _option3Controller = TextEditingController();
  final _option4Controller = TextEditingController();
  final _hint1Controller = TextEditingController();
  final _hint2Controller = TextEditingController();
  final _rewardTextController = TextEditingController();
  String? _selectedRewardItemId;
  String? _selectedRequiredItemId;
  final _decisionCode1Controller = TextEditingController();
  final _decisionCode2Controller = TextEditingController();
  final _decisionCode3Controller = TextEditingController();
  final _decisionCode4Controller = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();
  final _radiusController = TextEditingController();
  bool _isFetchingLocation = false;
  String? _backgroundImagePath;
  bool _isFinalClue = false;
  bool _autoplayMedia = false;

  List<ItemInteraction> _itemInteractions = [];
  List<PathStep> _pathSteps = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() => setState(() {}));

    _initializeRecorder();
    _loadAllItems();
    if (widget.existingClue != null) {
      _populateFieldsFromClue(widget.existingClue!);
    }
  }

  void _populateFieldsFromClue(Clue clue) {
    _nameController.text = clue.name ?? '';
    _codeController.text = clue.code;
    _nextClueCodeController.text = clue.nextClueCode ?? '';
    _autoTriggerNextClue = clue.autoTriggerNextClue;
    _skipCodeEntryScreen = clue.skipCodeEntryScreen;
    _type = clue.type;
    _contentController.text = clue.content;
    _descriptionController.text = clue.description ?? '';
    _imageEffect = clue.imageEffect;
    _textEffect = clue.textEffect;
    _isRiddle = clue.isRiddle;
    _backgroundImagePath = clue.backgroundImagePath;
    _selectedRequiredItemId = clue.requiredItemId;
    _isFinalClue = clue.isFinalClue;
    _itemInteractions = clue.itemInteractions.map((i) => ItemInteraction.fromJson(i.toJson())).toList();
    _pathSteps = clue.pathSteps.map((s) => PathStep(direction: s.direction, distance: s.distance)).toList();
    _autoplayMedia = clue.autoplayMedia;

    if (clue.isRiddle) {
      _questionController.text = clue.question!;
      _rewardTextController.text = clue.rewardText ?? '';
      _riddleType = clue.riddleType;
      _selectedRewardItemId = clue.rewardItemId;

      if (clue.riddleType == RiddleType.GPS) {
        _latitudeController.text = clue.latitude?.toString() ?? '';
        _longitudeController.text = clue.longitude?.toString() ?? '';
        _radiusController.text = clue.radius?.toString() ?? '';
      } else if (clue.isDecisionRiddle) {
        _option1Controller.text = clue.options![0];
        _decisionCode1Controller.text = clue.decisionNextClueCodes![0];
        _option2Controller.text = clue.options!.length > 1 ? clue.options![1] : '';
        _decisionCode2Controller.text = clue.decisionNextClueCodes!.length > 1 ? clue.decisionNextClueCodes![1] : '';
        _option3Controller.text = clue.options!.length > 2 ? clue.options![2] : '';
        _decisionCode3Controller.text = clue.decisionNextClueCodes!.length > 2 ? clue.decisionNextClueCodes![2] : '';
        _option4Controller.text = clue.options!.length > 3 ? clue.options![3] : '';
        _decisionCode4Controller.text = clue.decisionNextClueCodes!.length > 3 ? clue.decisionNextClueCodes![3] : '';
      } else if (clue.isPatternTraceRiddle) {
        _patternAnswerController.text = clue.patternAnswer ?? '';
        _hint1Controller.text = clue.hint1 ?? '';
        _hint2Controller.text = clue.hint2 ?? '';
      }
      else {
        _answerController.text = clue.answer ?? '';
        _hint1Controller.text = clue.hint1 ?? '';
        _hint2Controller.text = clue.hint2 ?? '';
        if (clue.isMultipleChoice) {
          _riddleType = RiddleType.MULTIPLE_CHOICE;
          _option1Controller.text = clue.options![0];
          _option2Controller.text = clue.options!.length > 1 ? clue.options![1] : '';
          _option3Controller.text = clue.options!.length > 2 ? clue.options![2] : '';
          _option4Controller.text = clue.options!.length > 3 ? clue.options![3] : '';
        }
      }
    }
  }

  Future<void> _initializeRecorder() async {
    final status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      throw RecordingPermissionException('Microphone permission not granted');
    }
    await _audioRecorder.openRecorder();
    setState(() => _isRecorderInitialized = true);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _audioRecorder.closeRecorder();
    _codeController.dispose();
    _nameController.dispose();
    _contentController.dispose();
    _descriptionController.dispose();
    _questionController.dispose();
    _answerController.dispose();
    _patternAnswerController.dispose();
    _option1Controller.dispose();
    _option2Controller.dispose();
    _option3Controller.dispose();
    _option4Controller.dispose();
    _hint1Controller.dispose();
    _hint2Controller.dispose();
    _rewardTextController.dispose();
    _nextClueCodeController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _radiusController.dispose();
    _decisionCode1Controller.dispose();
    _decisionCode2Controller.dispose();
    _decisionCode3Controller.dispose();
    _decisionCode4Controller.dispose();
    super.dispose();
  }

  Future<void> _loadAllItems() async {
    setState(() => _isLoadingItems = true);
    final globalItems = await _clueService.loadGlobalItems();
    final huntItems = widget.hunt.items.values.toList();
    
    final allItemsMap = { for (var item in huntItems) item.id : item };
    for (var gItem in globalItems) {
      allItemsMap.putIfAbsent(gItem.id, () => gItem);
    }

    if (mounted) {
      setState(() {
        _allItems = allItemsMap.values.toList();
        _isLoadingItems = false;
      });
    }
  }
  
  // ============================================================
  // GEÄNDERT: Die _save Methode ist jetzt async
  // ============================================================
  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      List<String> piecePaths = [];

      // ============================================================
      // NEU: Logik zum Erstellen der Puzzleteile beim Speichern
      // ============================================================
      if (_type == 'image' && _imageEffect == ImageEffect.PUZZLE && _contentController.text.isNotEmpty) {
        try {
          piecePaths = await _clueService.createPuzzlePieces(_contentController.text);
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Fehler beim Erstellen des Puzzles: $e'), backgroundColor: Colors.red),
            );
          }
          return; // Speichern abbrechen bei Fehler
        }
      }

      final options = [_option1Controller.text.trim(), _option2Controller.text.trim(), _option3Controller.text.trim(), _option4Controller.text.trim()].where((o) => o.isNotEmpty).toList();
      final decisionCodes = [_decisionCode1Controller.text.trim(), _decisionCode2Controller.text.trim(), _decisionCode3Controller.text.trim(), _decisionCode4Controller.text.trim()].sublist(0, options.length);

      final clue = Clue(
        code: _codeController.text.trim(),
        name: _nameController.text.trim().isEmpty ? null : _nameController.text.trim(),
        type: _type,
        content: _contentController.text.trim(),
        description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
        isFinalClue: _isFinalClue,
        imageEffect: _type == 'image' ? _imageEffect : ImageEffect.NONE,
        textEffect: _textEffect,
        nextClueCode: !_isFinalClue && _riddleType != RiddleType.DECISION && _nextClueCodeController.text.trim().isNotEmpty ? _nextClueCodeController.text.trim() : null,
        autoTriggerNextClue: _autoTriggerNextClue,
        skipCodeEntryScreen: _skipCodeEntryScreen,
        requiredItemId: _selectedRequiredItemId,
        question: _isRiddle ? _questionController.text.trim() : null,
        rewardText: _isRiddle && _rewardTextController.text.trim().isNotEmpty ? _rewardTextController.text.trim() : null,
        rewardItemId: _isRiddle ? _selectedRewardItemId : null,
        riddleType: _isRiddle ? _riddleType : RiddleType.TEXT,
        answer: _isRiddle && _riddleType != RiddleType.GPS && _riddleType != RiddleType.DECISION && _riddleType != RiddleType.PATTERN_TRACE ? _answerController.text.trim() : null,
        patternAnswer: _isRiddle && _riddleType == RiddleType.PATTERN_TRACE ? _patternAnswerController.text.trim() : null,
        options: _isRiddle && (_riddleType == RiddleType.MULTIPLE_CHOICE || _riddleType == RiddleType.DECISION) ? options : null,
        decisionNextClueCodes: _isRiddle && _riddleType == RiddleType.DECISION ? decisionCodes : null,
        hint1: _isRiddle && _riddleType != RiddleType.GPS && _riddleType != RiddleType.DECISION && _hint1Controller.text.trim().isNotEmpty ? _hint1Controller.text.trim() : null,
        hint2: _isRiddle && _riddleType != RiddleType.GPS && _riddleType != RiddleType.DECISION && _hint2Controller.text.trim().isNotEmpty ? _hint2Controller.text.trim() : null,
        latitude: _isRiddle && _riddleType == RiddleType.GPS ? double.tryParse(_latitudeController.text) : null,
        longitude: _isRiddle && _riddleType == RiddleType.GPS ? double.tryParse(_longitudeController.text) : null,
        radius: _isRiddle && _riddleType == RiddleType.GPS ? double.tryParse(_radiusController.text) : null,
        backgroundImagePath: _isRiddle && _riddleType == RiddleType.GPS ? _backgroundImagePath : null,
        itemInteractions: _itemInteractions,
        pathSteps: _isRiddle && _riddleType == RiddleType.PATH_DIRECTION ? _pathSteps : [],
        autoplayMedia: _autoplayMedia,
        puzzlePiecePaths: piecePaths, // NEU: Pfade übergeben
      );

      final updatedMap = {clue.code: clue};
      Navigator.pop(context, updatedMap);
    }
  }

  Future<void> _pickLocationOnMap() async {
    final initialLat = double.tryParse(_latitudeController.text);
    final initialLon = double.tryParse(_longitudeController.text);

    final result = await Navigator.push<MapPickerResult>(
      context,
      MaterialPageRoute(
        builder: (_) => MapPickerScreen(
          initialPoint: (initialLat != null && initialLon != null)
              ? LatLng(initialLat, initialLon)
              : null,
          initialRadius: null,
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _latitudeController.text = result.point.latitude.toStringAsFixed(6);
        _longitudeController.text = result.point.longitude.toStringAsFixed(6);
      });
    }
  }

  void _addPathStep() {
    setState(() {
      _pathSteps.add(PathStep(direction: 'Nord', distance: 10));
    });
  }

  void _removePathStep(int index) {
    setState(() {
      _pathSteps.removeAt(index);
    });
  }

  void _updatePathDirection(int index, String? newDirection) {
    if (newDirection != null) {
      setState(() {
        _pathSteps[index] = PathStep(direction: newDirection, distance: _pathSteps[index].distance);
      });
    }
  }

  void _updatePathDistance(int index, String newDistance) {
    final distance = int.tryParse(newDistance) ?? 0;
    _pathSteps[index] = PathStep(direction: _pathSteps[index].direction, distance: distance);
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isFetchingLocation = true);
    try {
      var permission = await Permission.location.request();
      if (permission.isGranted) {
        Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
        setState(() {
          _latitudeController.text = position.latitude.toString();
          _longitudeController.text = position.longitude.toString();
        });
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Standort-Berechtigung wurde verweigert.'), backgroundColor: Colors.red));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Standort konnte nicht abgerufen werden: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isFetchingLocation = false);
    }
  }

  Future<void> _pickMedia(ImageSource source) async {
    XFile? mediaFile;
    if (_type == 'image') {
      mediaFile = await _imagePicker.pickImage(source: source);
    } else if (_type == 'video') {
      mediaFile = await _imagePicker.pickVideo(source: source);
    }
    if (mediaFile != null) {
      await _saveMediaFile(mediaFile.path, mediaFile.name, _contentController);
    }
  }

  Future<void> _toggleRecording() async {
    if (!_isRecorderInitialized) return;

    if (_audioRecorder.isRecording) {
      final pathValue = await _audioRecorder.stopRecorder();
      if (pathValue != null) {
        await _saveMediaFile(pathValue, 'audio_aufnahme.m4a', _contentController);
      }
      if (mounted) setState(() => _isRecording = false);
    } else {
      final dir = await getApplicationDocumentsDirectory();
      final filePath = path.join(dir.path, '${_uuid.v4()}.m4a');
      await _audioRecorder.startRecorder(toFile: filePath, codec: Codec.aacMP4);
      if (mounted) setState(() => _isRecording = true);
    }
  }

  Future<void> _saveMediaFile(String originalPath, String originalName, TextEditingController controller) async {
    final dir = await getApplicationDocumentsDirectory();
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_$originalName';
    final newPath = path.join(dir.path, fileName);
    await File(originalPath).copy(newPath);
    if (mounted) {
      setState(() => controller.text = 'file://$newPath');
    }
  }

  Future<void> _pickGpsBackgroundImage() async {
    final XFile? image = await _imagePicker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (image == null) return;
    try {
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String fileExtension = path.extension(image.path);
      final String newFileName = '${_uuid.v4()}$fileExtension';
      final String savedImagePath = path.join(appDir.path, newFileName);
      await File(image.path).copy(savedImagePath);
      if (mounted) setState(() => _backgroundImagePath = savedImagePath);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Fehler beim Speichern des Bildes: $e')));
    }
  }

  bool _isContentTabValid() {
    if (_codeController.text.trim().isEmpty) return false;
    if (!_isRiddle && _contentController.text.trim().isEmpty) return false;
    return true;
  }
  
  bool _contentIsConfigured() {
    return _contentController.text.trim().isNotEmpty;
  }

  bool _isRiddleTabValid() {
    if(_isRiddle && _questionController.text.trim().isEmpty) return false;
    
    if (_isRiddle && _riddleType == RiddleType.DECISION) {
      if (_option1Controller.text.isNotEmpty && _decisionCode1Controller.text.isEmpty) return false;
      if (_option2Controller.text.isNotEmpty && _decisionCode2Controller.text.isEmpty) return false;
      if (_option3Controller.text.isNotEmpty && _decisionCode3Controller.text.isEmpty) return false;
      if (_option4Controller.text.isNotEmpty && _decisionCode4Controller.text.isEmpty) return false;
    }
    return true;
  }

  bool _riddleIsConfigured() {
    return _isRiddle;
  }

  bool _isLogicTabValid() {
    return true;
  }

  bool _logicIsConfigured() {
    return _nextClueCodeController.text.trim().isNotEmpty ||
        _isFinalClue ||
        _itemInteractions.isNotEmpty;
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.codeToEdit != null ? 'Station bearbeiten' : 'Neue Station'),
        actions: [IconButton(onPressed: _save, icon: const Icon(Icons.save))],
      ),
      body: _isLoadingItems
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              onChanged: () => setState(() {}),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(labelText: 'Stations-Name (optional)'),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _codeController,
                          decoration: const InputDecoration(labelText: 'Eindeutiger Stations-Code *'),
                          validator: (value) {
                            final code = value?.trim() ?? '';
                            if (code.isEmpty) return 'Der Code ist ein Pflichtfeld.';
                            if (widget.codeToEdit == null && widget.existingCodes.contains(code)) return 'Dieser Code existiert bereits.';
                            if (widget.codeToEdit != null && code != widget.codeToEdit && widget.existingCodes.contains(code)) return 'Dieser Code existiert bereits.';
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  TabBar(
                    controller: _tabController,
                    tabs: [
                      _buildTabWithIndicator('Inhalt', Icons.wysiwyg_outlined, _isContentTabValid(), _contentIsConfigured()),
                      _buildTabWithIndicator('Rätsel', Icons.extension_outlined, _isRiddleTabValid(), _riddleIsConfigured()),
                      _buildTabWithIndicator('Logik', Icons.alt_route_outlined, _isLogicTabValid(), _logicIsConfigured()),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildContentTab(),
                        _buildRiddleTab(),
                        _buildLogicTab(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildTabWithIndicator(String text, IconData icon, bool isValid, bool isConfigured) {
    return Tab(
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: isConfigured ? Colors.greenAccent : null),
              const SizedBox(width: 8),
              Text(text),
            ],
          ),
          if (!isValid)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: Colors.redAccent,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.star, size: 10, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
  
  Widget _buildContentTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ClueContentSection(
          type: _type,
          onTypeChanged: (value) => setState(() {
            _type = value!;
            _contentController.clear();
          }),
          contentController: _contentController,
          descriptionController: _descriptionController,
          imageEffect: _imageEffect,
          onImageEffectChanged: (value) => setState(() => _imageEffect = value!),
          textEffect: _textEffect,
          onTextEffectChanged: (value) => setState(() => _textEffect = value!),
          isRecording: _isRecording,
          onPickMedia: _pickMedia,
          onToggleRecording: _toggleRecording,
        ),
        if (_type == 'audio' || _type == 'video') ...[
          const SizedBox(height: 16),
          CheckboxListTile(
            title: const Text('Medium automatisch abspielen'),
            subtitle: const Text('Startet die Wiedergabe, sobald die Station geöffnet wird.'),
            value: _autoplayMedia,
            onChanged: (value) {
              setState(() {
                _autoplayMedia = value ?? false;
              });
            },
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          ),
        ],
        const SizedBox(height: 16),
        _buildRequiredItemDropdown(),
      ],
    );
  }

  Widget _buildRiddleTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CheckboxListTile(
          title: const Text('Optionalen Rätseltyp hinzufügen'),
          subtitle: const Text('Spieler muss eine Aufgabe lösen.'),
          value: _isRiddle,
          onChanged: (value) => setState(() => _isRiddle = value ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        if (_isRiddle)
          ClueRiddleSection(
            onPickLocationOnMap: _pickLocationOnMap, 
            questionController: _questionController,
            answerController: _answerController,
            patternAnswerController: _patternAnswerController,
            hint1Controller: _hint1Controller,
            hint2Controller: _hint2Controller,
            option1Controller: _option1Controller,
            option2Controller: _option2Controller,
            option3Controller: _option3Controller,
            option4Controller: _option4Controller,
            decisionCode1Controller: _decisionCode1Controller,
            decisionCode2Controller: _decisionCode2Controller,
            decisionCode3Controller: _decisionCode3Controller,
            decisionCode4Controller: _decisionCode4Controller,
            latitudeController: _latitudeController,
            longitudeController: _longitudeController,
            radiusController: _radiusController,
            rewardTextController: _rewardTextController,
            riddleType: _riddleType,
            isFetchingLocation: _isFetchingLocation,
            backgroundImagePath: _backgroundImagePath,
            selectedRewardItemId: _selectedRewardItemId,
            availableItems: _allItems,
            onRiddleTypeChanged: (value) => setState(() => _riddleType = value!),
            onGetCurrentLocation: _getCurrentLocation,
            onPickGpsBackgroundImage: _pickGpsBackgroundImage,
            onRemoveGpsBackgroundImage: () => setState(() => _backgroundImagePath = null),
            onRewardItemChanged: (itemId) => setState(() => _selectedRewardItemId = itemId),
            pathSteps: _pathSteps,
            onAddPathStep: _addPathStep,
            onRemovePathStep: _removePathStep,
            onPathDirectionChanged: _updatePathDirection,
            onPathDistanceChanged: _updatePathDistance,
          ),
      ],
    );
  }

  Widget _buildLogicTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSectionHeader('Nächster Schritt'),
        if (!_isFinalClue && _riddleType != RiddleType.DECISION) ...[
          TextFormField(
            controller: _nextClueCodeController,
            decoration: const InputDecoration(
              labelText: 'Code für nächste Station',
              hintText: 'z.B. ADLER3',
            ),
          ),
          CheckboxListTile(
            title: const Text('Nächste Station automatisch starten'),
            value: _autoTriggerNextClue,
            onChanged: (value) => setState(() => _autoTriggerNextClue = value ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
          CheckboxListTile(
            title: const Text('Code-Eingabe überspringen'),
            subtitle: const Text('Direkt zur nächsten Station springen'),
            value: _skipCodeEntryScreen,
            onChanged: _autoTriggerNextClue 
                ? (value) => setState(() => _skipCodeEntryScreen = value ?? false)
                : null,
            controlAffinity: ListTileControlAffinity.leading,
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ],
        const Divider(height: 40, thickness: 1),
        _buildItemInteractionsSection(),
        const Divider(height: 40, thickness: 1),
        CheckboxListTile(
          title: const Text('Dies ist die finale Station der Mission'),
          value: _isFinalClue,
          onChanged: (value) => setState(() => _isFinalClue = value ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }

  Widget _buildRequiredItemDropdown() {
    final items = List<Item>.from(_allItems)
      ..sort((a, b) => a.name.compareTo(b.name));

    final dropdownItems = [
      const DropdownMenuItem<String>(
        value: null,
        child: Text('Kein Item erforderlich', style: TextStyle(fontStyle: FontStyle.italic)),
      ),
      ...items.map((item) => DropdownMenuItem<String>(
          value: item.id,
          child: Text(item.name),
        )),
    ];
    
    final finalValue = items.any((item) => item.id == _selectedRequiredItemId) ? _selectedRequiredItemId : null;

    return DropdownButtonFormField<String>(
      value: finalValue,
      items: dropdownItems,
      onChanged: (itemId) => setState(() => _selectedRequiredItemId = itemId),
      decoration: const InputDecoration(
        labelText: 'Benötigtes Item (optional)',
        hintText: 'Spieler muss dieses Item besitzen',
      ),
    );
  }

  Widget _buildItemInteractionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Interaktive Gegenstände'),
        Text(
          'Definiere hier, was passiert, wenn ein Spieler einen Gegenstand auf dieses Bild anwendet.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        if (_itemInteractions.isEmpty)
          const Center(child: Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Text('Noch keine Interaktionen definiert.'),
          )),
        ..._itemInteractions.map((interaction) {
          final item = _allItems.firstWhere((i) => i.id == interaction.itemId, orElse: () => Item(id: '?', name: 'Unbekannt', thumbnailPath: '', contentType: ItemContentType.text, content: ''));
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: ListTile(
              leading: const Icon(Icons.touch_app_outlined),
              title: Text('Wenn benutzt: "${item.name}"'),
              subtitle: Text('Neuer Inhalt: ${interaction.successContent.split('/').last}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_note_outlined),
                    onPressed: () => _showInteractionEditorDialog(existingInteraction: interaction),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    onPressed: () => setState(() => _itemInteractions.remove(interaction)),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
        const SizedBox(height: 16),
        Center(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Interaktion hinzufügen'),
            onPressed: () => _showInteractionEditorDialog(),
          ),
        ),
      ],
    );
  }

  Future<void> _showInteractionEditorDialog({ItemInteraction? existingInteraction}) async {
    final isEditing = existingInteraction != null;
    
    String? selectedItemId = isEditing ? existingInteraction.itemId : null;
    final successContentController = TextEditingController(text: isEditing ? existingInteraction.successContent : '');
    final successDescriptionController = TextEditingController(text: isEditing ? existingInteraction.successDescription : '');
    final failureMessageController = TextEditingController(text: isEditing ? existingInteraction.failureMessage : '');
    String successContentType = isEditing ? existingInteraction.successContentType : 'image';

    Future<void> pickSuccessImage(ImageSource source) async {
      final XFile? mediaFile = await _imagePicker.pickImage(source: source);
      if (mediaFile != null) {
        await _saveMediaFile(mediaFile.path, mediaFile.name, successContentController);
      }
    }

    final result = await showDialog<ItemInteraction?>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEditing ? 'Interaktion bearbeiten' : 'Neue Interaktion'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      value: selectedItemId,
                      items: _allItems.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))).toList(),
                      onChanged: (value) => setDialogState(() => selectedItemId = value),
                      decoration: const InputDecoration(labelText: 'Auslöser-Item'),
                    ),
                    const SizedBox(height: 24),
                    const Text('Ergebnis bei Erfolg', style: TextStyle(fontWeight: FontWeight.bold)),
                    DropdownButtonFormField<String>(
                      value: successContentType,
                      items: const [
                        DropdownMenuItem(value: 'image', child: Text('Neues Bild')),
                        DropdownMenuItem(value: 'text', child: Text('Neuer Text')),
                      ],
                      onChanged: (value) => setDialogState(() => successContentType = value!),
                      decoration: const InputDecoration(labelText: 'Neuer Inhaltstyp'),
                    ),
                    
                    if (successContentType == 'image')
                      Column(
                        children: [
                          TextFormField(
                            controller: successContentController,
                            readOnly: true,
                            decoration: const InputDecoration(labelText: 'Neuer Bildpfad'),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              IconButton(icon: const Icon(Icons.photo_library), tooltip: 'Galerie', onPressed: () => pickSuccessImage(ImageSource.gallery)),
                              IconButton(icon: const Icon(Icons.camera_alt), tooltip: 'Kamera', onPressed: () => pickSuccessImage(ImageSource.camera)),
                            ],
                          )
                        ],
                      )
                    else 
                      TextFormField(
                        controller: successContentController,
                        decoration: const InputDecoration(labelText: 'Neuer Text'),
                      ),

                    TextFormField(
                      controller: successDescriptionController,
                      decoration: const InputDecoration(labelText: 'Neue Beschreibung (optional)'),
                    ),
                    const SizedBox(height: 24),
                    const Text('Ergebnis bei Misserfolg (Optional)', style: TextStyle(fontWeight: FontWeight.bold)),
                    TextFormField(
                      controller: failureMessageController,
                      decoration: const InputDecoration(labelText: 'Fehlermeldung'),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Abbrechen')),
                ElevatedButton(
                  onPressed: () {
                    if (selectedItemId == null || successContentController.text.isEmpty) {
                       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Bitte Item und Erfolgs-Inhalt festlegen.'),
                        backgroundColor: Colors.red,
                      ));
                      return;
                    }
                    final newInteraction = ItemInteraction(
                      itemId: selectedItemId!,
                      successContent: successContentController.text,
                      successContentType: successContentType,
                      failureMessage: failureMessageController.text.trim().isEmpty ? null : failureMessageController.text.trim(),
                      successDescription: successDescriptionController.text.trim().isEmpty ? null : successDescriptionController.text.trim(),
                    );
                    Navigator.pop(context, newInteraction);
                  },
                  child: const Text('Speichern'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != null) {
      setState(() {
        if (isEditing) {
          final index = _itemInteractions.indexOf(existingInteraction);
          if (index != -1) _itemInteractions[index] = result;
        } else {
          _itemInteractions.add(result);
        }
      });
    }
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20),
      ),
    );
  }
}
