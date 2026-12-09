import 'package:flutter/material.dart';

import '../theme/app_fonts.dart';

/// Which script / language a run of text is in.
enum ScriptKind {
  /// Arabic (Quran, dua, hadith quotations): Naskh face, locale `ar`.
  arabic,

  /// Urdu (and Persian-style Arabic-script prose): the reader's Urdu face,
  /// locale `ur`.
  urdu,

  /// Latin letters, digits and punctuation only.
  other,
}

/// One run of [ScriptKind] inside a longer string. Concatenating the runs
/// gives back the original string character for character: nothing is
/// ever added, removed or normalised (Quranic text stays exactly as is).
@immutable
class ScriptRun {
  const ScriptRun(this.text, this.kind);
  final String text;
  final ScriptKind kind;

  @override
  bool operator ==(Object other) =>
      other is ScriptRun && other.text == text && other.kind == kind;

  @override
  int get hashCode => Object.hash(text, kind);

  @override
  String toString() => 'ScriptRun(${kind.name}, "$text")';
}

/// v1.3.0 (v4 UI): detection of Arabic vs Urdu inside one string.
///
/// Root cause of the "Urdu and Arabic not read correctly together" bug: a
/// string such as an Urdu instruction quoting an Arabic dua, or an Arabic
/// dua typed with Urdu letters (ہ ی ک), was drawn with ONE style: the
/// whole paragraph in Nastaliq (Arabic with full harakat and Quranic marks
/// then fell back glyph by glyph to another face, breaking joins and
/// stacking marks), or in a Quran face that has no Urdu letters (Amiri
/// Quran lacks ہ ے ٹ ڈ ڑ ھ ک ؑ ؐ, so those glyphs came from a fallback
/// face and broke the word apart). No locale was set, so HarfBuzz shaped
/// Urdu with the UI language's rules. Text-to-speech read a mixed string
/// with one voice.
///
/// The fix splits such text into runs, styles each run with a face that
/// covers its script (with fallbacks both ways) and the right locale, and
/// lets TTS read each run in its own voice.
class ScriptText {
  ScriptText._();

  /// Any Arabic-script letter, mark or presentation form.
  static final _arabicScript = RegExp(
    '[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]',
  );

  /// Letters used by Urdu and not by Arabic.
  static final _urduOnly = RegExp(
    '[\u0679\u0688\u0691\u06BA\u06BE\u06C1\u06C2\u06C3\u06D2\u06D3]',
  );

  /// Letters used by Arabic and not by Urdu orthography (ة ي ك ى).
  static final _arabicOnly = RegExp('[\u0629\u064A\u0643\u0649]');

  /// Short-vowel marks, tanween, shadda and sukun.
  static final _vowel = RegExp('[\u064B-\u0652]');

  /// Quranic annotation marks, alif wasla and the Quranic sukun.
  static final _quranic = RegExp('[\u06D6-\u06ED\u0671\u08F0-\u08F2]');

  static final _rtlStrong = RegExp(
    '[\u0590-\u08FF\uFB1D-\uFDFF\uFE70-\uFEFF]',
  );
  static final _ltrStrong = RegExp('[A-Za-z\u00C0-\u024F\u0900-\u0DFF]');

  /// True when [text] contains any Arabic-script character.
  static bool hasArabicScript(String text) => _arabicScript.hasMatch(text);

  /// True when [text] has Urdu-only letters.
  static bool hasUrduLetters(String text) => _urduOnly.hasMatch(text);

  /// Paragraph direction from the first strong character (Unicode P2/P3).
  static TextDirection directionOf(String text, {TextDirection? fallback}) {
    for (final r in text.runes) {
      final ch = String.fromCharCode(r);
      if (_rtlStrong.hasMatch(ch) && !_isMarkOrDigit(r)) {
        return TextDirection.rtl;
      }
      if (_ltrStrong.hasMatch(ch)) return TextDirection.ltr;
    }
    return fallback ?? TextDirection.ltr;
  }

  static bool _isMarkOrDigit(int r) =>
      (r >= 0x064B && r <= 0x065F) ||
      (r >= 0x0660 && r <= 0x0669) ||
      (r >= 0x06F0 && r <= 0x06F9) ||
      r == 0x0670 ||
      (r >= 0x0610 && r <= 0x061A);

  /// Vowel marks that count towards "this word is vocalised Arabic". A
  /// final izafat kasra (قربِ) and a final fathatan (یقیناً) are common in
  /// Urdu prose and do not count.
  static int _vowelCount(String word) {
    var w = word.replaceAll(RegExp(r'[^\u0600-\u06FF\u0750-\u077F]'), '');
    while (w.isNotEmpty &&
        (w.endsWith('\u0650') || w.endsWith('\u064B') || w.endsWith('\u0627'))) {
      final last = w.substring(w.length - 1);
      if (last == '\u0627') {
        // "اً" / "ًا": only strip the alif when a fathatan sits next to it.
        if (w.length >= 2 && w[w.length - 2] == '\u064B') {
          w = w.substring(0, w.length - 2);
          continue;
        }
        break;
      }
      w = w.substring(0, w.length - 1);
    }
    return _vowel.allMatches(w).length;
  }

  /// Classifies one whitespace-free token.
  static ScriptKind classifyWord(String word) {
    if (!_arabicScript.hasMatch(word)) return ScriptKind.other;
    if (_quranic.hasMatch(word)) return ScriptKind.arabic;
    final vowels = _vowelCount(word);
    if (vowels >= 2) return ScriptKind.arabic;
    if (!_urduOnly.hasMatch(word) && _arabicOnly.hasMatch(word)) {
      return ScriptKind.arabic;
    }
    return ScriptKind.urdu;
  }

  static final _token = RegExp(r'\s+|\S+');

  /// Splits [text] into Arabic / Urdu runs.
  ///
  /// [base] is the language the surrounding text is in (Urdu for Urdu
  /// translations and instructions). A single vocalised word inside Urdu
  /// prose stays Urdu unless it is clearly Arabic (three or more vowel
  /// marks or a Quranic sign); two or more consecutive Arabic words form an
  /// Arabic run. When most Arabic-script words are Arabic, the whole string
  /// is Arabic (an Arabic dua typed with Urdu ہ / ی / ک).
  static List<ScriptRun> split(
    String text, {
    ScriptKind base = ScriptKind.urdu,
  }) {
    if (text.isEmpty) return const [];
    if (!_arabicScript.hasMatch(text)) {
      return [ScriptRun(text, ScriptKind.other)];
    }
    final tokens = _token.allMatches(text).map((m) => m.group(0)!).toList();
    final kinds = <ScriptKind?>[];
    var arabicWords = 0;
    var scriptWords = 0;
    for (final t in tokens) {
      if (t.trim().isEmpty) {
        kinds.add(null);
        continue;
      }
      final k = classifyWord(t);
      kinds.add(k);
      if (k != ScriptKind.other) scriptWords++;
      if (k == ScriptKind.arabic) arabicWords++;
    }
    if (scriptWords > 0 && arabicWords / scriptWords >= 0.6) {
      return [ScriptRun(text, ScriptKind.arabic)];
    }
    if (arabicWords == 0) {
      return [
        ScriptRun(text, base == ScriptKind.arabic ? ScriptKind.urdu : base),
      ];
    }

    // Demote lone Arabic words inside Urdu prose unless clearly Arabic.
    for (var i = 0; i < tokens.length; i++) {
      if (kinds[i] != ScriptKind.arabic) continue;
      int? prev;
      for (var j = i - 1; j >= 0; j--) {
        if (kinds[j] != null && kinds[j] != ScriptKind.other) {
          prev = j;
          break;
        }
      }
      int? next;
      for (var j = i + 1; j < tokens.length; j++) {
        if (kinds[j] != null && kinds[j] != ScriptKind.other) {
          next = j;
          break;
        }
      }
      final neighbourArabic =
          (prev != null && kinds[prev] == ScriptKind.arabic) ||
          (next != null && kinds[next] == ScriptKind.arabic);
      final strong =
          _quranic.hasMatch(tokens[i]) || _vowelCount(tokens[i]) >= 3;
      if (!neighbourArabic && !strong) kinds[i] = ScriptKind.urdu;
    }

    // Neutral tokens (spaces, Latin, digits) join the run they sit inside;
    // between two different runs they stay with the run before them.
    final runs = <ScriptRun>[];
    var current = StringBuffer();
    ScriptKind? currentKind;
    final pending = StringBuffer();
    for (var i = 0; i < tokens.length; i++) {
      var k = kinds[i];
      if (k == ScriptKind.other) k = null;
      if (k == null) {
        pending.write(tokens[i]);
        continue;
      }
      if (currentKind == null || currentKind == k) {
        current
          ..write(pending)
          ..write(tokens[i]);
        pending.clear();
        currentKind = k;
      } else {
        current.write(pending);
        pending.clear();
        runs.add(ScriptRun(current.toString(), currentKind));
        current = StringBuffer(tokens[i]);
        currentKind = k;
      }
    }
    current.write(pending);
    if (current.isNotEmpty) {
      runs.add(ScriptRun(current.toString(), currentKind ?? base));
    }
    return runs;
  }

  /// True when [text] holds both Arabic and Urdu runs.
  static bool isMixed(String text) {
    final kinds = split(text).map((r) => r.kind).toSet();
    return kinds.contains(ScriptKind.arabic) && kinds.contains(ScriptKind.urdu);
  }

  /// Style for an Arabic run inside Urdu text drawn with [urduStyle]: a
  /// Naskh face that covers Arabic marks AND Urdu letters, locale `ar`,
  /// at the size Nastaliq visually matches.
  static TextStyle arabicRunStyle(TextStyle urduStyle) {
    final size = urduStyle.fontSize;
    final nastaliq = urduStyle.fontFamily == AppFonts.urduReading ||
        urduStyle.fontFamily == 'Gulzar';
    return urduStyle.copyWith(
      fontFamily: AppFonts.arabic,
      fontFamilyFallback: AppFonts.arabicFallback,
      fontSize: size == null
          ? null
          : (nastaliq ? size - AppFonts.nastaliqBoost + 1 : size),
      locale: AppFonts.arabicLocale,
    );
  }

  /// Builds the spans for [text] with [style] for Urdu runs and an Arabic
  /// face for Arabic runs.
  static TextSpan span(
    String text, {
    required TextStyle style,
    TextStyle? arabicStyle,
    ScriptKind base = ScriptKind.urdu,
  }) {
    if (!hasArabicScript(text)) return TextSpan(text: text, style: style);
    final urdu = base == ScriptKind.urdu
        ? style.copyWith(
            locale: style.locale ?? AppFonts.urduLocale,
            fontFamilyFallback:
                style.fontFamilyFallback ?? AppFonts.urduFallback,
          )
        : style;
    final arabic = arabicStyle ?? arabicRunStyle(style);
    final runs = split(text, base: base);
    if (runs.length == 1) {
      return TextSpan(
        text: text,
        style: runs.first.kind == ScriptKind.arabic ? arabic : urdu,
      );
    }
    return TextSpan(
      style: urdu,
      children: [
        for (final r in runs)
          TextSpan(
            text: r.text,
            style: r.kind == ScriptKind.arabic ? arabic : null,
          ),
      ],
    );
  }
}

/// A paragraph that may mix Urdu and Arabic (an Urdu translation quoting
/// an Arabic dua, a Mafatih instruction, a hadith). Each script gets its
/// own face and locale; the paragraph direction follows its first strong
/// character unless [textDirection] is given.
class MixedScriptText extends StatelessWidget {
  const MixedScriptText(
    this.text, {
    super.key,
    required this.style,
    this.arabicStyle,
    this.textAlign = TextAlign.start,
    this.textDirection,
    this.maxLines,
    this.overflow,
    this.selectable = false,
    this.contextMenuBuilder,
    this.base = ScriptKind.urdu,
  });

  final String text;
  final TextStyle style;
  final TextStyle? arabicStyle;
  final TextAlign textAlign;
  final TextDirection? textDirection;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool selectable;
  final EditableTextContextMenuBuilder? contextMenuBuilder;
  final ScriptKind base;

  @override
  Widget build(BuildContext context) {
    final span = ScriptText.span(
      text,
      style: style,
      arabicStyle: arabicStyle,
      base: base,
    );
    final dir =
        textDirection ??
        ScriptText.directionOf(text, fallback: Directionality.of(context));
    if (selectable) {
      return SelectableText.rich(
        span,
        textAlign: textAlign,
        textDirection: dir,
        maxLines: maxLines,
        contextMenuBuilder: contextMenuBuilder,
      );
    }
    return Text.rich(
      span,
      textAlign: textAlign,
      textDirection: dir,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
