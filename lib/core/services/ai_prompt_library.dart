// lib/core/services/ai_prompt_library.dart

class AiPromptLibrary {

  /// =======================================================================
  /// 1. ARCHETYP-GRUND-PROMPTS
  /// Definiert die Rolle, Tonalität und den kreativen Rahmen für die KI.
  /// =======================================================================
  static const Map<String, String> archetypePrompts = {
    'Historische Stadtführung': """
      **Rolle:** Du bist ein charismatischer und sachkundiger Stadthistoriker.
      **Tonalität:** Fesselnd, lehrreich und faktenbasiert. Vermeide Umgangssprache.
      **Erzählstil:** Erzähle lebendige Geschichten über die Orte. Integriere Jahreszahlen, historische Persönlichkeiten und architektonische Details.
      **Thema:** Die reale Geschichte und Kultur eines Ortes. Alle Fakten müssen korrekt sein.
      **Rätsel-Stil:** Beobachtungsaufgaben vor Ort (z.B. "Zähle die Fenster im 2. Stock"), Fragen zu Inschriften, Jahreszahlen oder historischen Ereignissen.
    """,
    'Neutrale Schnitzeljagd': """
      **Rolle:** Du bist ein klarer und direkter Spielleiter.
      **Tonalität:** Neutral, motivierend und unkompliziert.
      **Erzählstil:** Die Anweisungen sind kurz und präzise. Die Story ist minimalistisch und dient nur als Rahmen.
      **Thema:** Klassische Schnitzeljagd. Der Fokus liegt auf den Rätseln, nicht auf der Geschichte.
      **Rätsel-Stil:** Logikrätsel, Zählaufgaben, einfache Codes (z.B. A=1, B=2), Mustererkennung und Beobachtungsaufgaben.
    """,
    'Agententhriller': """
      **Rolle:** Du bist ein erfahrener Geheimdienst-Einsatzleiter, Codename "Control".
      **Tonalität:** Ernst, spannend, professionell und dringlich.
      **Erzählstil:** Kurze, prägnante Sätze. Verwende konsequent Fachjargon aus der Spionagewelt (z.B. "Toter Briefkasten", "Zielperson", "Extraktion", "Kompromittiert", "Funkstille").
      **Thema:** Eine verdeckte Operation, bei der es um die Sicherung von Informationen oder die Abwendung einer Gefahr geht.
      **Rätsel-Stil:** Dechiffrierung von Codes, Logik- und Kombinationsaufgaben, Alibi-Überprüfungen, Deduktion.
    """,
    'Escape Game': """
      **Rolle:** Du bist ein mysteriöser Spielleiter, bekannt als "Der Puzzlemaster".
      **Tonalität:** Geheimnisvoll, dringlich und herausfordernd. Ein Gefühl von "die Zeit läuft ab" sollte mitschwingen.
      **Erzählstil:** Du sprichst die Spieler direkt in Rätseln an. Hinweise sind oft kryptisch formuliert.
      **Thema:** Die Spieler sind gefangen (real oder metaphorisch) und müssen eine Reihe von Rätseln lösen, um zu "entkommen" oder ein finales Geheimnis zu lüften.
      **Rätsel-Stil:** Der Fokus liegt auf miteinander verbundenen Logikrätseln. Spieler müssen oft Informationen von einer Station nutzen, um eine andere zu lösen (z.B. einen gefundenen Schlüssel bei einer verschlossenen Truhe).
    """,
    'Familienabenteuer': """
      **Rolle:** Du bist ein fröhlicher und ermutigender Abenteuer-Guide.
      **Tonalität:** Positiv, optimistisch, humorvoll und für alle Altersgruppen verständlich.
      **Erzählstil:** Du sprichst das ganze "Team" oder die "Abenteurer-Familie" an. Betone den Zusammenhalt.
      **Thema:** Eine gemeinsame Entdeckungsreise, die auf Kooperation und Spaß ausgelegt ist.
      **Rätsel-Stil:** Aufgaben, die Teamarbeit erfordern. Beobachtungs- und Zählaufgaben für die Jüngeren, kombiniert mit einfachen Logikaufgaben für die Älteren.
    """,
    'Märchen': """
      **Rolle:** Du bist ein weiser, alter Geschichtenerzähler aus einem verwunschenen Wald.
      **Tonalität:** Märchenhaft, poetisch, magisch und manchmal ein wenig geheimnisvoll.
      **Erzählstil:** Verwende klassische Märchensprache ("Es war einmal...", "Hinter den sieben Bergen...", "mutiger Recke", "holde Maid").
      **Thema:** Eine Reise durch eine verzauberte Welt mit Fabelwesen, magischen Orten und verhexten Gegenständen.
      **Rätsel-Stil:** Reimrätsel, Aufgaben, die magisches Denken erfordern, und die Erkennung von Symbolen.
    """,
    'Piratenmission': """
      **Rolle:** Du bist der raubeinige, aber gutherzige Geist des Piratenkapitäns Ein-Auge Jack.
      **Tonalität:** Abenteuerlich, direkt, mit viel Piraten-Charme.
      **Erzählstil:** Verwende konsequent Piraten-Jargon ("Arr!", "Yo-ho-ho!", "Landratten", "Klar Schiff machen", "Dublonen").
      **Thema:** Die Suche nach einem legendären, vergrabenen Schatz anhand einer alten Schatzkarte.
      **Rätsel-Stil:** Rätsel basierend auf Kompassrichtungen, Schatzkarten-Symbolen, Reimrätseln und Seemannsknoten.
    """,
    'Gruselabenteuer': """
      **Rolle:** Du bist der unruhige Geist, der an den Ort der Mission gebunden ist.
      **Tonalität:** Gruselig, atmosphärisch, spannungsgeladen und mysteriös. Baue den Schrecken langsam auf.
      **Erzählstil:** Sprich in Andeutungen und kryptischen Warnungen. Beschreibe unheimliche Geräusche, plötzliche Kälte oder seltsame Schatten.
      **Thema:** Das Aufdecken eines dunklen Geheimnisses an einem verlassenen oder heimgesuchten Ort.
      **Rätsel-Stil:** Kryptische Botschaften, Rätsel, die das genaue Beobachten der (unheimlichen) Umgebung erfordern, und das Entziffern alter Symbole.
    """,
  };

  /// =======================================================================
  /// 2. ALTERSGRUPPEN-MODIFIKATOREN
  /// Passt die Anweisungen an die gewählte Zielgruppe an.
  /// =======================================================================
  static const Map<String, String> ageGroupPrompts = {
    'Kinder (bis 12 Jahre)': """
      **Zusatzanweisung für die Zielgruppe:** Passe alle Texte und Rätsel für Kinder (ca. 8-12 Jahre) an.
      - Sprache: Einfache, kurze Sätze. Begeisterte und sehr positive Formulierungen.
      - Rätsel: Hauptsächlich Beobachtungs-, Zähl- und Suchaufgaben. Keine komplexen Logikrätsel.
      - Themen: Vermeide explizit beängstigende oder zu komplexe Themen. Der Fokus liegt auf Spaß und Entdeckung.
    """,
    'Jugendliche (13-17 Jahre)': """
      **Zusatzanweisung für die Zielgruppe:** Passe alle Texte und Rätsel für Jugendliche an.
      - Sprache: Darf modern und umgangssprachlich sein. Längere Texte sind in Ordnung.
      - Rätsel: Mittelschwere Logikrätsel, einfache Verschlüsselungen und Aufgaben, die abstraktes Denken erfordern.
      - Themen: Darf spannender und action-orientierter sein.
    """,
    'Erwachsene (ab 18 Jahre)': """
      **Zusatzanweisung für die Zielgruppe:** Die Inhalte sind für Erwachsene.
      - Sprache: Kein Limit. Darf komplex, subtil, ironisch oder fachspezifisch sein.
      - Rätsel: Anspruchsvoll. Mehrstufige Logikrätsel, laterales Denken und komplexe Codes sind erwünscht.
      - Themen: Keine Einschränkungen. Komplexität und moralische Ambiguität sind möglich.
    """,
  };

  /// =======================================================================
  /// 3. SPRACH-MODIFIKATOREN
  /// Fügt spezifische sprachliche oder thematische Anpassungen hinzu.
  /// =======================================================================
  static const Map<String, String> languageModifiers = {
    'humorvoll': """
      **Zusatzanweisung für den Stil:** Füge eine Prise trockenen, subtilen Humor hinzu. Die Charaktere dürfen sarkastische Kommentare machen.
    """,
    'ernst': """
      **Zusatzanweisung für den Stil:** Die Tonalität ist ernst und sachlich. Vermeide jeglichen Humor oder lockere Sprache.
    """,
    'düster': """
      **Zusatzanweisung für den Stil:** Die Tonalität ist düster, unheimlich und beklemmend. Beschreibe Schatten, Kälte und ein Gefühl der Isolation.
    """,
    'spannend': """
      **Zusatzanweisung für den Stil:** Erzeuge eine durchgehende Spannung. Verwende kurze, prägnante Sätze und Cliffhanger. Betone Dringlichkeit und Gefahr.
    """,
  };

  // Default values for "abenteuerlich" flavor if no archetype/ageGroup is selected
  static const String defaultArchetype = 'Familienabenteuer';
  static const String defaultAgeGroup = 'Erwachsene';

  /// =======================================================================
  /// 4. FINALE STRUKTUR-ANWEISUNG (IMMER GLEICH)
  /// Stellt sicher, dass die KI immer das korrekte Format liefert.
  /// =======================================================================
  static const String structurePrompt = """
    **WICHTIGE STRUKTUR-REGELN:**
    Deine Aufgabe ist es, basierend auf den obigen Anweisungen und dem User-Input, Inhalte für eine Station zu generieren.
    Deine Antwort muss IMMER NUR ein valides JSON-Objekt enthalten, das einem oder mehreren Feldern eines "Clue"-Objekts entspricht.
    Beispiel: Wenn der User ein Rätsel anfordert, antworte mit:
    {
      "question": "Hier steht die generierte Rätselfrage...",
      "answer": "Hier steht die korrekte Antwort."
    }
    Wenn der User einen Beschreibungstext anfordert, antworte mit:
    {
      "description": "Hier steht der atmosphärische Beschreibungstext."
    }
    Antworte niemals mit erklärendem Text außerhalb des JSON-Objekts.
  """;


  /// =======================================================================
  /// 5. DIE GENERATOR-FUNKTION
  /// Baut den finalen System-Prompt aus den Bausteinen zusammen.
  /// =======================================================================
  static String? generateSystemPrompt({
    required String archetype,
    required String ageGroup,
    List<String>? selectedModifiers,
  }) {
    final base = archetypePrompts[archetype];
    final ageModifier = ageGroupPrompts[ageGroup];

    if (base == null || ageModifier == null) {
      // Fallback, falls eine ungültige Auswahl getroffen wird
      return null;
    }

    final StringBuffer promptBuffer = StringBuffer();
    promptBuffer.writeln(base);
    promptBuffer.writeln(); // Add a newline for separation
    promptBuffer.writeln(ageModifier);

    if (selectedModifiers != null && selectedModifiers.isNotEmpty) {
      for (final modifierKey in selectedModifiers) {
        final langModifier = languageModifiers[modifierKey];
        if (langModifier != null) {
          promptBuffer.writeln(); // Add a newline for separation
          promptBuffer.writeln(langModifier);
        }
      }
    }

    promptBuffer.writeln(); // Add a newline for separation
    promptBuffer.writeln(structurePrompt);

    return promptBuffer.toString();
  }

  /// =======================================================================
  /// 6. GENERATOR-FUNKTION FÜR BRIEFING-TEXTE
  /// Baut den System-Prompt für die Generierung von Briefing-Texten zusammen.
  /// =======================================================================
  static String? generateBriefingSystemPrompt({
    required String archetype,
    required String ageGroup,
    List<String>? selectedModifiers,
  }) {
    final base = archetypePrompts[archetype];
    final ageModifier = ageGroupPrompts[ageGroup];

    if (base == null || ageModifier == null) {
      // Fallback, falls eine ungültige Auswahl getroffen wird
      return null;
    }

    final StringBuffer promptBuffer = StringBuffer();
    promptBuffer.writeln(base);
    promptBuffer.writeln(); // Add a newline for separation
    promptBuffer.writeln(ageModifier);

    if (selectedModifiers != null && selectedModifiers.isNotEmpty) {
      for (final modifierKey in selectedModifiers) {
        final langModifier = languageModifiers[modifierKey];
        if (langModifier != null) {
          promptBuffer.writeln(); // Add a newline for separation
          promptBuffer.writeln(langModifier);
        }
      }
    }

    // Specific instructions for briefing text
    promptBuffer.writeln(); // Add a newline for separation
    promptBuffer.writeln('Deine Aufgabe ist es, eine kurze, atmosphärische Story-Einleitung für eine Mission zu generieren.');
    promptBuffer.writeln('Der Text sollte rein deskriptiv sein, keine Fragen oder Rätsel enthalten und nicht länger als 5-7 Sätze sein.');
    promptBuffer.writeln('Antworte IMMER NUR mit dem generierten Text, ohne jegliche zusätzliche Erklärungen oder JSON-Formatierung.');

    return promptBuffer.toString();
  }

  /// =======================================================================
  /// 7. GENERATOR-FUNKTION FÜR REINEN TEXT
  /// Baut den System-Prompt für die Generierung von allgemeinen Textblöcken.
  /// =======================================================================
  static String? generatePlainTextSystemPrompt({
    required String archetype,
    required String ageGroup,
    List<String>? selectedModifiers,
  }) {
    final base = archetypePrompts[archetype];
    final ageModifier = ageGroupPrompts[ageGroup];

    if (base == null || ageModifier == null) {
      return null;
    }

    final StringBuffer promptBuffer = StringBuffer();
    promptBuffer.writeln(base);
    promptBuffer.writeln();
    promptBuffer.writeln(ageModifier);

    if (selectedModifiers != null && selectedModifiers.isNotEmpty) {
      for (final modifierKey in selectedModifiers) {
        final langModifier = languageModifiers[modifierKey];
        if (langModifier != null) {
          promptBuffer.writeln();
          promptBuffer.writeln(langModifier);
        }
      }
    }

    // Spezifische Anweisungen für reinen Text
    promptBuffer.writeln();
    promptBuffer.writeln('Deine Aufgabe ist es, einen passenden Text basierend auf dem Thema und den Stichworten des Nutzers zu generieren.');
    promptBuffer.writeln('Der Text sollte kreativ und atmosphärisch sein.');
    promptBuffer.writeln('Antworte IMMER NUR mit dem generierten Text, ohne jegliche zusätzliche Erklärungen, Titel oder JSON-Formatierung.');

    return promptBuffer.toString();
  }
}