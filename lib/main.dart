// lib/main.dart

import 'package:clue_master/core/theme/theme_provider.dart';
import 'package:clue_master/features/home/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();

Future<void> main() async {
  // Stellt sicher, dass die Flutter-Bindungen initialisiert sind.
  WidgetsFlutterBinding.ensureInitialized();

  // Lädt die .env-Datei, bevor die App startet
  await dotenv.load(fileName: ".env");

  // NEU: Sperrt die App-Ausrichtung auf das Hochformat.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  runApp(const ClueMasterApp());
}

class ClueMasterApp extends StatelessWidget {
  const ClueMasterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'MissionControl by Sven Kompe',
            theme: themeProvider.materialTheme,
            home: const SplashScreen(),
            navigatorObservers: [routeObserver],
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
