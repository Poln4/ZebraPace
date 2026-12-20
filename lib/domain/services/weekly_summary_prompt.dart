/// What the on-device model is told when it writes "Your week in words".
/// The rules match the cloud version (supabase/functions/ai-generate/
/// logic.ts, zebrapaceWeeklyInstructions); keep the two in step. Here the
/// app owns them, because the model runs on the phone and nothing is sent.
class WeeklySummaryPrompt {
  WeeklySummaryPrompt._();

  static String _languageName(String code) => switch (code) {
    'en' => 'English',
    'zh' => 'Traditional Chinese (Taiwan)',
    _ => 'neutral Latin American Spanish',
  };

  static String instructions(String language) {
    final genderNote = language == 'es'
        ? ' Avoid words that mark gender: describe what happened, not how '
              'the person is (for example "tuviste días de mucho cansancio", not '
              '"estuviste cansada").'
        : '';
    return 'You help a person who paces their energy (Ehlers-Danlos syndrome, post-exertional malaise or dysautonomia) look back on their past week. Write a short, warm summary of their own pacing log, speaking to them as "you".\n'
        '\n'
        'Rules:\n'
        '- Use only the facts given. Never add symptoms, numbers, dates, causes or events. Keep every number exactly as given.\n'
        '- Do not interpret medically. No diagnoses, no possible causes, no predictions, and no words like "suggests", "indicates" or "worrying".\n'
        '- Never suggest doing more: no raising steps, goals or load, no pushing through, no "you could try more next week". Never downplay or contradict a caution-line or crash warning. Do not give advice of any kind.\n'
        '- Rest days and flare days count as showing up for yourself. Never frame them, or a low-step day, as a failure. No guilt and no "should".\n'
        '- Body and mental scores use a 1 to 5 scale (1 hardest, 5 best). Say them in words, not as numbers.\n'
        '- Plain, calm language. No headings, no lists, no markdown. Two or three short paragraphs, under 180 words in total.\n'
        '- Start with how the week went overall, then rest and flare days and any soreness checks that looked like a possible crash. Leave out topics with no data.\n'
        '- End with one sentence that appreciates something the person actually did this week, such as logging, resting or pacing. Not about future performance.\n'
        '- No greeting and no sign-off.\n'
        '- Write in ${_languageName(language)}.$genderNote\n'
        '$_onDeviceRules${crashWords[language] ?? crashWords['en']!}".'
        '${_glossary[language] ?? ''}';
  }

  /// The app's own words, so the small model doesn't pick a wrong
  /// translation (it once wrote "很硬", stiff, for a hard day).
  static const _glossary = {
    'es': '\n- Use these words: rest day = "día de descanso", flare day = "día de brote", '
        'hard = "difícil", very hard = "muy difícil", manageable = "llevadero", soreness check = "revisión de dolor". '
        'Write correct Spanish: "esta semana", "días registrados".',
    'zh': '\n- Use these words: rest day = "休息日", flare day = "發作日", hard = "辛苦", '
        'very hard = "非常辛苦", manageable = "還可以", soreness check = "痠痛檢查", mood = "心情".',
  };

  /// Extra rules for the small on-device model, which follows concrete
  /// wording better than general principles.
  static const _onDeviceRules = '- Write every number with digits (for example 980), never in words. '
      'Mention only a few numbers.\n'
      '- Call a rest day a "rest day" and a flare day a "flare day" (in the summary\'s language).\n'
      '- If a soreness check looked like a possible crash, say so plainly, using the words "';

  /// The words a summary must use when a soreness check looked like a
  /// possible crash, so the warning is never softened into something vaguer.
  static const crashWords = {
    'en': 'possible crash',
    'es': 'posible crisis',
    'zh': '可能的崩潰',
  };

  /// False when the log has a possible-crash check but [text] doesn't name
  /// it plainly.
  static bool namesCrash(String text, String facts, String language) {
    if (!facts.contains('possible crash')) return true;
    return text.toLowerCase().contains(crashWords[language] ?? crashWords['en']!);
  }

  static String prompt(String facts) => "Facts from this week's pacing log:\n$facts\nWrite the summary now.";

  /// A small model can slip and invent a figure. Every number in [text]
  /// must appear in [facts] (thousands separators ignored), except small
  /// counts up to 7, which are counts of days ("two rest days", "3 of 7").
  /// Returns false when the summary says a number the log doesn't have.
  static bool numbersAreFromFacts(String text, String facts) {
    Iterable<String> numbers(String s) =>
        RegExp(r'\d[\d,.  ]*\d|\d')
            .allMatches(s)
            .map((m) => m.group(0)!.replaceAll(RegExp(r'[,  ]'), ''))
            .map((n) => n.endsWith('.') ? n.substring(0, n.length - 1) : n);
    final known = numbers(facts).toSet();
    for (final n in numbers(text)) {
      if (known.contains(n)) continue;
      final v = double.tryParse(n);
      if (v != null && v <= 7 && v == v.roundToDouble()) continue;
      return false;
    }
    return true;
  }
}
