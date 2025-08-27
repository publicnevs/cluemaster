# NFC Implementation Handover Document

## 1. Project Goal

The objective was to implement a "Proof of Concept" for NFC (Near Field Communication) functionality within the Clue Master app. The goal is to allow users to scan an NFC tag to trigger an action, simulating the discovery of a clue in a real-world scavenger hunt.

This initial implementation focuses solely on **reading** an NFC tag from the main mission selection screen and displaying its content in a dialog.

---

## 2. Troubleshooting Journey & Analysis

The implementation process encountered several persistent errors, primarily related to the `nfc_manager` package's API.

### Initial Implementation

The first step was to add the `nfc_manager` dependency, configure the Android and iOS platform files (`AndroidManifest.xml` and `Info.plist`), and add a test button and the scanning logic to `hunt_selection_screen.dart`.

### Problem 1: File Corruption and Initial Errors

An early modification attempt resulted in a corrupted Dart file, where the entire class was duplicated. This caused `duplicate_definition` errors.

Simultaneously, two other errors appeared:
- `missing_required_argument`: The `startSession` method call was missing the mandatory `pollingOptions` parameter.
- `undefined_identifier`: The compiler could not find the definition for the `Ndef` class, which is essential for reading NFC data.

**Attempted Fix 1:** I corrected the file corruption by removing the duplicated code and added the `pollingOptions` parameter. However, the `undefined_identifier` error for `Ndef` persisted.

### Problem 2: Persistent `Undefined name 'Ndef'` Error

This was the most stubborn issue. Despite `nfc_manager` being imported, the Dart analyzer in the environment could not resolve the `Ndef` class. This suggests a potential issue with how the package's components are exported or how the local environment resolves them.

**Attempted Fix 2:** I rewrote the entire scanning function (`_startNfcScan`) with more explicit types and clearer error handling, hoping to guide the analyzer. This attempt failed and introduced new errors related to incorrect parameters in the `stopSession` method (`errorMessage` is not a valid parameter).

**Attempted Fix 3 (Successful):** The final and successful solution was to use a **prefixed import**.
- The import statement was changed from `import 'package:nfc_manager/nfc_manager.dart';` to `import 'package:nfc_manager/nfc_manager.dart' as nfc_manager;`.
- Every call to a class or method from the package was then prefixed (e.g., `nfc_manager.NfcManager.instance`, `nfc_manager.Ndef.from(tag)`).

This approach removes all ambiguity for the compiler, explicitly stating where to find `Ndef`, `NfcManager`, `NfcTag`, etc. This resolved the `undefined_identifier` error completely.

### Suspected Issues & Recommendations for Experts

1.  **Environment-Specific Resolution:** The fact that a prefixed import was necessary suggests that there might be something specific to the development environment causing issues with how Dart resolves package exports. It's worth investigating if there are other dependencies that might have conflicting class names, although it's unlikely.
2.  **Xcode Configuration:** The iOS implementation **requires** a manual step in Xcode: adding the "Near Field Communication Tag Reading" capability. This cannot be done programmatically and is a critical step for the feature to work on Apple devices.
3.  **NFC Tag Types:** The current code polls for `iso14443` and `iso15693` tag types. While common, testing should be done with various NFC tags (NTAG213, NTAG215, etc.) to ensure broad compatibility.

---

## 3. File Manifest

Here are the complete contents of all files modified or created for this feature.

### `pubspec.yaml`

```yaml
name: clue_master
description: "A new Flutter project."
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: '>=3.2.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.2
  flutter_dotenv: ^5.1.0
  google_generative_ai: ^0.4.7
  
  # GPS-Funktionalität
  geolocator: ^12.0.0
  flutter_compass: ^0.8.0
  permission_handler: ^11.4.0
  local_auth: ^2.2.0
  flutter_map: ^6.1.0
  latlong2: ^0.9.1

  # Bildbearbeitung und UI
  image: ^4.3.0
  flutter_markdown: ^0.7.3
  path_provider: ^2.1.0
  cupertino_icons: ^1.0.0
  image_picker: ^1.0.0
  uuid: ^4.0.0
  path: ^1.9.0
  saver_gallery: ^3.0.6
  # Audio
  flutter_sound: ^9.2.13
  just_audio: ^0.9.40
  audio_session: ^0.1.20
  
  # Scanner und andere Features
  mobile_scanner: ^5.2.3
  video_player: ^2.8.6
  intl: ^0.19.0
  qr_flutter: ^4.1.0
  pinput: ^4.0.0
  vibration: ^3.1.3
  auto_size_text: ^3.0.0
  torch_light: ^1.0.0
  url_launcher: ^6.3.0
  
  # Sharing und Export
  archive: ^3.6.1
  share_plus: ^7.2.2
  flutter_svg: ^2.0.10+1
  file_picker: ^10.2.0
  confetti: ^0.7.0
  http: ^1.2.1
  nfc_manager: ^4.0.2

  # KORRIGIERT: Veraltetes Paket ersetzt
  
  

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.2

flutter:
  uses-material-design: true
  assets:
    - assets/hunts.json
    - assets/codes.json
    - assets/images/
    - assets/audio/
    - assets/fonts/
    - .env

  fonts:
    - family: SpecialElite
      fonts:
        - asset: assets/fonts/SpecialElite-Regular.ttf
```

### `android/app/src/main/AndroidManifest.xml`

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Bestehende Berechtigung -->
    <uses-permission android:name="android.permission.CAMERA" />

    <!-- NEUE BERECHTIGUNGEN FÜR GPS -->
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
    <uses-permission android:name="android.permission.RECORD_AUDIO" />
    <uses-feature android:name="android.hardware.nfc" android:required="false" />
    <uses-permission android:name="android.permission.NFC" />
    <uses-permission android:name="android.permission.USE_BIOMETRIC"/>

    <application
        android:label="Mission Control"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher">
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop"
            android:taskAffinity=""
            android:theme="@style/LaunchTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
            android:hardwareAccelerated="true"
            android:windowSoftInputMode="adjustResize">
            <!-- Specifies an Android theme to apply to this Activity as soon as
                 the Android process has started. This theme is visible to the user
                 while the Flutter UI initializes. After that, this theme continues
                 to determine the Window background behind the Flutter UI. -->
            <meta-data
              android:name="io.flutter.embedding.android.NormalTheme"
              android:resource="@style/NormalTheme"
              />
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity>
        <!-- Don't delete the meta-data below.
             This is used by the Flutter tool to generate GeneratedPluginRegistrant.java -->
        <meta-data
            android:name="flutterEmbedding"
            android:value="2" />
    </application>
    <!-- Required to query activities that can process text, see:
         https://developer.android.com/training/package-visibility and
         https://developer.android.com/reference/android/content/Intent#ACTION_PROCESS_TEXT.

         In particular, this is used by the Flutter engine in io.flutter.plugin.text.ProcessTextPlugin. -->
    <queries>
        <intent>
            <action android:name="android.intent.action.PROCESS_TEXT"/>
            <data android:mimeType="text/plain"/>
        </intent>
    </queries>
</manifest>
```

### `ios/Runner/Info.plist`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleDevelopmentRegion</key>
	<string>$(DEVELOPMENT_LANGUAGE)</string>
	<key>CFBundleDisplayName</key>
	<string>Clue Master</string>
	<key>CFBundleExecutable</key>
	<string>$(EXECUTABLE_NAME)</string>
	<key>CFBundleIdentifier</key>
	<string>$(PRODUCT_BUNDLE_IDENTIFIER)</string>
	<key>CFBundleInfoDictionaryVersion</key>
	<string>6.0</string>
	<key>CFBundleName</key>
	<string>clue_master</string>
	<key>CFBundlePackageType</key>
	<string>APPL</string>
	<key>CFBundleShortVersionString</key>
	<string>$(FLUTTER_BUILD_NAME)</string>
	<key>CFBundleSignature</key>
	<string>????</string>
	<key>CFBundleVersion</key>
	<string>$(FLUTTER_BUILD_NUMBER)</string>
	<key>LSRequiresIPhoneOS</key>
	<true/>
	<key>UILaunchStoryboardName</key>
	<string>LaunchScreen</string>
	<key>UIMainStoryboardFile</key>
	<string>Main</string>
	<key>UISupportedInterfaceOrientations</key>
	<array>
		<string>UIInterfaceOrientationPortrait</string>
		<string>UIInterfaceOrientationLandscapeLeft</string>
		<string>UIInterfaceOrientationLandscapeRight</string>
	</array>
	<key>UISupportedInterfaceOrientations~ipad</key>
	<array>
		<string>UIInterfaceOrientationPortrait</string>
		<string>UIInterfaceOrientationPortraitUpsideDown</string>
		<string>UIInterfaceOrientationLandscapeLeft</string>
		<string>UIInterfaceOrientationLandscapeRight</string>
	</array>
	<key>CADisableMinimumFrameDurationOnPhone</key>
	<true/>
	<key>UIApplicationSupportsIndirectInputEvents</key>
	<true/>
	<key>NFCReaderUsageDescription</key>
	<string>Wird zum Scannen von Missions-Hinweisen benötigt.</string>
</dict>
</plist>
```

### `lib/features/home/hunt_selection_screen.dart`

```dart
// lib/features/home/hunt_selection_screen.dart

// ignore_for_file: use_build_context_synchronously

import 'dart:convert';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:clue_master/data/models/hunt_progress.dart';
import 'package:flutter/material.dart';
import 'package:nfc_manager/nfc_manager.dart' as nfc_manager;

import '../../core/services/import_export_service.dart';
import '../../data/models/hunt.dart';
import '../../data/repositories/hunt_repository.dart';
import '../admin/admin_login_screen.dart';
import '../clue/statistics_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../shared/about_screen.dart';
import 'briefing_screen.dart';
import 'home_screen.dart';

class HuntSelectionScreen extends StatefulWidget {
  const HuntSelectionScreen({super.key});

  @override
  State<HuntSelectionScreen> createState() => _HuntSelectionScreenState();
}

class _HuntSelectionScreenState extends State<HuntSelectionScreen> {
  final _huntRepository = HuntRepository();
  final _importExportService = ImportExportService();
  List<Hunt> _hunts = [];
  Map<String, HuntProgress> _ongoingProgress = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    final loadedHunts = await _huntRepository.loadHunts();
    final loadedProgress = await _huntRepository.loadOngoingProgress();
    if (mounted) {
      setState(() {
        _hunts = loadedHunts;
        _ongoingProgress = loadedProgress;
        _isLoading = false;
      });
    }
  }

  void _navigateToGame(Hunt hunt, HuntProgress progress) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: HomeScreen.routeName),
        builder: (_) {
          if (hunt.briefingText != null &&
              hunt.briefingText!.trim().isNotEmpty &&
              progress.startTime == null) {
            return BriefingScreen(hunt: hunt);
          } else {
            return HomeScreen(
              hunt: hunt,
              huntProgress: progress,
            );
          }
        },
      ),
    );
    _loadData();
  }

  void _selectHunt(Hunt hunt) async {
    final savedProgress = _ongoingProgress[hunt.name];

    if (savedProgress != null) {
      final choice = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Mission fortsetzen?'),
          content: const Text(
              'Du hast bei dieser Mission bereits Fortschritt erzielt. Möchtest du weiterspielen oder von vorne beginnen?'),
          actions: [
            TextButton.icon(
              icon: const Icon(Icons.restart_alt),
              onPressed: () => Navigator.pop(context, 'reset'),
              label: const Text('Neu starten'),
              style: TextButton.styleFrom(foregroundColor: Colors.white70),
            ),
            TextButton.icon(
              icon: const Icon(Icons.flight_takeoff),
              onPressed: () => Navigator.pop(context, 'continue'),
              label: const Text('Fortsetzen'),
            ),
          ],
        ),
      );

      if (choice == 'reset') {
        _ongoingProgress.remove(hunt.name);
        await _huntRepository.saveOngoingProgress(_ongoingProgress);
        await _huntRepository.resetHuntProgress(hunt);
        final allHunts = await _huntRepository.loadHunts();
        final freshHunt = allHunts.firstWhere((h) => h.name == hunt.name);
        final newProgress = HuntProgress(
          huntName: freshHunt.name,
          collectedItemIds: Set<String>.from(freshHunt.startingItemIds),
        );
        _navigateToGame(freshHunt, newProgress);
      } else if (choice == 'continue') {
        _navigateToGame(hunt, savedProgress);
      }
    } else {
      final newProgress = HuntProgress(
        huntName: hunt.name,
        collectedItemIds: Set<String>.from(hunt.startingItemIds),
      );
      _navigateToGame(hunt, newProgress);
    }
  }

  Future<void> _importHunt() async {
    final result = await _importExportService.importHunt();
    if (!mounted) return;

    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Import abgebrochen.')),
      );
    } else if (result == "ERROR") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Fehler: Die Datei konnte nicht importiert werden.'),
            backgroundColor: Colors.red),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text('Die Mission "$result" wurde erfolgreich importiert.'),
            backgroundColor: Colors.green),
      );
      _loadData();
    }
  }

  void _navigateToAdmin() async {
    final refreshIsNeeded = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
    );

    if (refreshIsNeeded == true && mounted) {
      _loadData();
    }
  }

  Future<void> _startNfcScan(BuildContext context) async {
    // Check if NFC is available on the device
    bool isAvailable = await nfc_manager.NfcManager.instance.isAvailable();
    if (!isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('NFC is not available on this device.')),
      );
      return;
    }

    // Show a dialog while waiting for an NFC tag
    showDialog(
      context: context,
      builder: (context) => const AlertDialog(
        title: Text("Scanning for NFC Tag"),
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text("Hold a tag near the phone..."),
          ],
        ),
      ),
    );

    try {
      // Start an NFC session and listen for a tag
      nfc_manager.NfcManager.instance.startSession(
        pollingOptions: {
          nfc_manager.NfcPollingOption.iso14443,
          nfc_manager.NfcPollingOption.iso15693,
        },
        onDiscovered: (nfc_manager.NfcTag tag) async {
          try {
            // Try to read NDEF data from the tag
            final ndef = nfc_manager.Ndef.from(tag);
            if (ndef == null || ndef.cachedMessage == null) {
              debugPrint('No NDEF message found on the tag.');
              nfc_manager.NfcManager.instance.stopSession();
              return;
            }

            // Decode the first record's payload as text
            final record = ndef.cachedMessage!.records.first;
            final languageCodeLength = record.payload[0] & 0x3F;
            final text = utf8.decode(record.payload.sublist(1 + languageCodeLength));

            // Stop the NFC session
            nfc_manager.NfcManager.instance.stopSession();

            // Close the loading dialog
            Navigator.of(context, rootNavigator: true).pop();

            // Show the result in a new dialog
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text("NFC Tag Read!"),
                content: Text("Content: $text"),
                actions: [
                  TextButton(
                    child: const Text("OK"),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            );
          } catch (e) {
            debugPrint("Error reading NFC tag: $e");
            nfc_manager.NfcManager.instance.stopSession();
            Navigator.of(context, rootNavigator: true).pop();
          }
        },
      );
    } catch (e) {
      debugPrint("NFC Error: $e");
      nfc_manager.NfcManager.instance.stopSession();
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AutoSizeText(
          'MISSIONS',
          maxLines: 1,
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.nfc),
            tooltip: 'NFC Test-Scan starten',
            onPressed: () {
              _startNfcScan(context); // Wir erstellen diese Funktion gleich
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Liste neu laden',
            onPressed: () {
              _loadData();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Liste wurde aktualisiert.'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.emoji_events_outlined),
            tooltip: 'Meine Erfolge',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StatisticsScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'Über diese App',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.admin_panel_settings),
            tooltip: 'Admin-Bereich',
            onPressed: _navigateToAdmin,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _hunts.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      'Keine Missionen verfügbar. Bitte importiere eine .cluemaster Datei.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(8.0),
                  itemCount: _hunts.length,
                  itemBuilder: (context, index) {
                    final hunt = _hunts[index];

                    return Card(
                      clipBehavior: Clip.antiAlias,
                      margin: const EdgeInsets.symmetric(vertical: 6.0),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .primary
                              .withOpacity(0.2),
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                        title: Text(hunt.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${hunt.clues.length} Stationen'),
                        trailing: const Icon(
                          Icons.chevron_right,
                          color: Colors.white54,
                        ),
                        onTap: () => _selectHunt(hunt),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _importHunt,
        label: const Text('Mission importieren'),
        icon: const Icon(Icons.file_download),
      ),
    );
  }
}
```
