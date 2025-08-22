// lib/features/clue/credits_screen.dart

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

  // Funktion zum Öffnen deines PayPal-Links
  Future<void> _launchURL() async {
    // ==== HIER DEINEN PAYPAL-NAMEN EINTRAGEN! ====
    final Uri url = Uri.parse('https://paypal.me/SKompe'); // Z.B. 'https://paypal.me/Sven123'
    
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      // Fallback oder Fehlermeldung, falls der Link nicht geöffnet werden kann
      debugPrint('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              const Text(
                'MissionControl',
                style: TextStyle(
                  fontSize: 36,
                  fontFamily: 'SpecialElite',
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Eine App von Sven Kompe',
                style: TextStyle(fontSize: 18),
              ),
              const Text(
                '(C) 2025',
                style: TextStyle(color: Colors.white54),
              ),
              const SizedBox(height: 32),

              // ==== HIER IST DER NEUE TEXT ====
              const Text(
                'Ich hoffe, die Mission hat dir genauso viel Spaß gemacht wie mir die Entwicklung dieser App! Jede Tasse Kaffee hilft dabei, neue Abenteuer und Funktionen zu erschaffen.\n\nVielen Dank für deine Unterstützung!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                  height: 1.5,
                ),
              ),
              
              const Spacer(),
              ElevatedButton.icon(
                onPressed: _launchURL,
                icon: const Icon(Icons.coffee_outlined),
                label: const Text('Spendier mir einen Kaffee'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                child: const Text('Zurück zum Hauptmenü'),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}