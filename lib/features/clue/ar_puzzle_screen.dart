import 'package:ar_quido/ar_quido.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import '../../data/models/clue.dart';

class ARPuzzleScreen extends StatefulWidget {
  final Clue clue;
  const ARPuzzleScreen({super.key, required this.clue});

  @override
  State<ARPuzzleScreen> createState() => _ARPuzzleScreenState();
}

class _ARPuzzleScreenState extends State<ARPuzzleScreen> {
  bool _markerFound = false;
  String _statusMessage = 'Richte die Kamera auf das Zielbild...';

  @override
  Widget build(BuildContext context) {
    // Sicherheitsprüfung, falls kein Marker-Bild im Rätsel definiert ist
    if (widget.clue.arMarkerImagePath == null || widget.clue.arMarkerImagePath!.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Fehler')),
        body: const Center(
          child: Text('Für dieses Rätsel wurde kein Marker-Bild konfiguriert.'),
        ),
      );
    }

    // Überprüfen, ob die Datei existiert
    final File imageFile = File(widget.clue.arMarkerImagePath!);
    if (!imageFile.existsSync()) {
      return Scaffold(
        appBar: AppBar(title: const Text('Fehler')),
        body: Center(
          child: Text('Marker-Bild konnte nicht gefunden werden: ${widget.clue.arMarkerImagePath}'),
        ),
      );
    }

    // Benutze nur den Dateinamen ohne Pfad und Erweiterung
    final String imagePath = widget.clue.arMarkerImagePath!;
    final String imageName = imagePath.split('/').last.split('.').first;

    debugPrint("📸 Versuche Marker-Bild zu erkennen: $imageName");

    return Scaffold(
      appBar: AppBar(
        title: const Text('AR-Scanner'),
        backgroundColor: Colors.black.withOpacity(0.5),
      ),
      body: Stack(
        children: [
          // WICHTIG: Hier nehmen wir an, dass die ARQuidoView das Bild über referenceImageNames sucht
          // UND dass das Bild im assets/reference_images Verzeichnis ist.
          // Da dies bei Ihnen nicht der Fall ist (das Bild ist in einem dynamischen Pfad),
          // wird dieser Ansatz wahrscheinlich nicht funktionieren.
          ARQuidoView(
            referenceImageNames: [imageName],
            onImageDetected: (detectedImageName) {
              if (!_markerFound) {
                setState(() {
                  _markerFound = true;
                });
                debugPrint("✅ Marker '$detectedImageName' gefunden!");
              }
            },
            onError: (errorMessage) {
              debugPrint("❌ AR-Fehler: $errorMessage");
              setState(() {
                _statusMessage = 'Fehler: $errorMessage';
              });
            },
          ),
          
          // Dieser Text wird nur angezeigt, wenn der Marker noch NICHT gefunden wurde
          if (!_markerFound)
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: double.infinity,
                color: Colors.black.withOpacity(0.5),
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  _statusMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                ),
              ),
            ),
          
          // Dieses Widget erscheint, sobald der Marker gefunden wurde
          if (_markerFound)
            Align(
              alignment: Alignment.center,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  widget.clue.arTextToShow ?? "FEHLER",
                  style: const TextStyle(
                    color: Colors.amber,
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}