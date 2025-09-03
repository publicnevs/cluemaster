// lib/main.dart

import 'package:clue_master/core/theme/theme_provider.dart';
import 'package:clue_master/features/home/splash_screen.dart';
import 'package:clue_master/features/admin/state/hunt_provider.dart';
import 'package:clue_master/features/admin/state/desktop_editor_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

/// Ein [RouteObserver], um Navigationsereignisse in der App zu beobachten.
///
/// Dies kann verwendet werden, um auf Bildschirmwechsel zu reagieren, z. B. für
/// Logging, Zustandsverwaltung oder andere Aktionen, die beim Navigieren
/// zwischen den Bildschirmen ausgeführt werden müssen.
final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();

/// Der Haupteinstiegspunkt für die ClueMaster-Anwendung.
///
/// Diese Funktion initialisiert die notwendigen Flutter-Bindungen, lädt
/// Umgebungsvariablen aus einer `.env`-Datei, sperrt die Geräteausrichtung
/// auf das Hochformat und startet die App mit den globalen Providern.
Future<void> main() async {
  // Stellt sicher, dass die Flutter-Bindungen initialisiert sind, bevor
  // plattformspezifischer Code ausgeführt wird.
  WidgetsFlutterBinding.ensureInitialized();

  // Lädt Umgebungsvariablen aus der .env-Datei. Dies ist nützlich für die
  // Verwaltung von Konfigurationen wie API-Schlüsseln, ohne sie fest im
  // Code zu verankern.
  await dotenv.load(fileName: ".env");

  // Sperrt die App-Ausrichtung auf das Hochformat, um eine konsistente
  // Benutzererfahrung zu gewährleisten.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Startet die App und stellt globale Zustands-Provider zur Verfügung.
  // MultiProvider wird verwendet, um mehrere Provider effizient zu bündeln.
  runApp(
    MultiProvider(
      providers: [
        // Stellt den ThemeProvider für das dynamische Theming der App bereit.
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        // Stellt den HuntProvider für die Verwaltung des Zustands der Schnitzeljagd bereit.
        ChangeNotifierProvider(create: (_) => HuntProvider()),
        // Stellt den DesktopEditorProvider für die Verwaltung des Zustands des Desktop-Editors bereit.
        ChangeNotifierProvider(create: (_) => DesktopEditorProvider()),
      ],
      child: const ClueMasterApp(),
    ),
  );
}

/// Das Root-Widget der ClueMaster-Anwendung.
///
/// Dieses Widget ist ein [StatelessWidget], das die grundlegende Struktur der
/// App mit `MaterialApp` aufbaut. Es verwendet einen [Consumer], um auf
/// Änderungen im [ThemeProvider] zu reagieren und das App-Theme entsprechend
/// zu aktualisieren.
class ClueMasterApp extends StatelessWidget {
  /// Erstellt eine Instanz von ClueMasterApp.
  const ClueMasterApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Der Consumer lauscht auf Änderungen im ThemeProvider und baut die
    // MaterialApp bei jeder Änderung neu auf.
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'MissionControl by Sven Kompe',
          theme: themeProvider.materialTheme,
          // Der SplashScreen wird als erster Bildschirm der App angezeigt.
          home: const SplashScreen(),
          // Registriert den globalen RouteObserver, um die Navigation zu beobachten.
          navigatorObservers: [routeObserver],
          // Versteckt das "Debug"-Banner in der oberen rechten Ecke.
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}
