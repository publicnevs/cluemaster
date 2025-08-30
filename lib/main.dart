// lib/main.dart

import 'package:clue_master/core/theme/theme_provider.dart';
import 'package:clue_master/features/home/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart'; // NEUER IMPORT
import 'package:provider/provider.dart';
import 'package:clue_master/features/admin/state/hunts_provider.dart';

final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();

Future<void> main() async {
  // NEU: Lädt die .env-Datei, bevor die App startet
  await dotenv.load(fileName: ".env");
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => HuntsProvider()), // NEU
      ],
      child: const ClueMasterApp(),
    ),
  );
}

class ClueMasterApp extends StatelessWidget {
  const ClueMasterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'MissionControl by Sven Kompe',
          theme: themeProvider.materialTheme,
          home: const SplashScreen(),
          navigatorObservers: [routeObserver],
        );
      },
    );
  }
}
