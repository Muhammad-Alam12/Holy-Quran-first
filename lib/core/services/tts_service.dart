import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';

import '../utils/arabic_tts.dart';
import '../utils/script_text.dart';

/// Device text-to-speech for learners: reads Arabic, Urdu or English aloud.
/// Uses the voices installed on the phone (Google Speech Services on most
/// Android phones). Nothing is sent to the internet.
class TtsService extends GetxService {
  static TtsService get to => Get.isRegistered<TtsService>()
      ? Get.find<TtsService>()
      : Get.put(TtsService(), permanent: true);

  FlutterTts? _tts;
  final RxBool speaking = false.obs;

  /// Text currently being read (used to highlight the active button).
  final RxString current = ''.obs;

  /// 1.0 normal, 0.7 slow, 0.45 very slow (learner mode).
  final RxDouble speed = 0.7.obs;

  bool _stopRequested = false;

  FlutterTts get _engine {
    final t = _tts;
    if (t != null) return t;
    final n = FlutterTts();
    try {
      n.setStartHandler(() => speaking.value = true);
      n.setCompletionHandler(() {});
      n.setCancelHandler(() => speaking.value = false);
      n.setErrorHandler((_) => speaking.value = false);
      n.awaitSpeakCompletion(true);
    } catch (_) {}
    return _tts = n;
  }

  static final _urduOnly = RegExp('[ٹڈڑںےۓہھپچژگ]');
  static final _arabicScript = RegExp('[\u0600-\u06FF\u0750-\u077F]');

  /// Picks a voice language from the script of [text].
  static String detectLanguage(String text) {
    if (_arabicScript.hasMatch(text)) {
      // An Arabic dua typed with Urdu letters (ہ ی ک) is still Arabic.
      final runs = ScriptText.split(text);
      if (runs.length == 1 && runs.first.kind == ScriptKind.arabic) {
        return 'ar-SA';
      }
      return _urduOnly.hasMatch(text) ? 'ur-PK' : 'ar-SA';
    }
    return 'en-US';
  }

  /// v1.3.0: a string that mixes Urdu and Arabic (an Urdu instruction
  /// quoting a dua) is read run by run, each in its own voice, instead of
  /// the whole string in one voice. Returns (text, language) pairs.
  static List<(String, String)> voicePlan(String text, {String? language}) {
    final clean = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (clean.isEmpty) return const [];
    if (language != null && !language.startsWith('ur')) {
      return [(clean, language)];
    }
    final runs = ScriptText.split(clean);
    final hasAr = runs.any((r) => r.kind == ScriptKind.arabic);
    final hasUr = runs.any((r) => r.kind == ScriptKind.urdu);
    if (!(hasAr && hasUr)) return [(clean, language ?? detectLanguage(clean))];
    final out = <(String, String)>[];
    for (final r in runs) {
      final t = r.text.trim();
      if (t.isEmpty || !ScriptText.hasArabicScript(t)) {
        if (t.isNotEmpty && out.isNotEmpty) {
          out[out.length - 1] = ('${out.last.$1} $t', out.last.$2);
        }
        continue;
      }
      final lang = r.kind == ScriptKind.arabic ? 'ar-SA' : 'ur-PK';
      if (out.isNotEmpty && out.last.$2 == lang) {
        out[out.length - 1] = ('${out.last.$1} $t', lang);
      } else {
        out.add((t, lang));
      }
    }
    return out;
  }

  /// Splits long text into pieces the engine accepts (< 3,500 chars).
  static List<String> chunks(String text, {int max = 3500}) {
    final out = <String>[];
    var rest = text.trim();
    while (rest.length > max) {
      var cut = rest.lastIndexOf(RegExp(r'[.!?۔؟\n،,]'), max);
      if (cut < max ~/ 3) cut = rest.lastIndexOf(' ', max);
      if (cut <= 0) cut = max;
      out.add(rest.substring(0, cut + 1).trim());
      rest = rest.substring(cut + 1).trim();
    }
    if (rest.isNotEmpty) out.add(rest);
    return out;
  }

  /// Reads [text] aloud. Returns an error message for the user, or null.
  Future<String?> speak(String text, {String? language, double? rate}) async {
    final clean = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (clean.isEmpty) return null;
    await stop();
    _stopRequested = false;
    final plan = voicePlan(clean, language: language);
    if (plan.length > 1) {
      // Mixed Urdu + Arabic: one voice per run.
      for (final (part, lang) in plan) {
        if (_stopRequested) break;
        final err = await _speakOne(part, lang, rate);
        if (err != null) return err;
      }
      return null;
    }
    return _speakOne(text, plan.isEmpty ? 'en-US' : plan.first.$2, rate);
  }

  Future<String?> _speakOne(String text, String lang, double? rate) async {
    final clean = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    try {
      final e = _engine;
      final ok = await e.isLanguageAvailable(lang);
      if (ok == false || ok == 0) {
        // Fall back to the base language (e.g. 'ar') before giving up.
        final base = lang.split('-').first;
        final ok2 = await e.isLanguageAvailable(base);
        if (ok2 == false || ok2 == 0) {
          return _missingVoice(lang);
        }
        await e.setLanguage(base);
      } else {
        await e.setLanguage(lang);
      }
      // Android engine: 0.5 is normal speed.
      await e.setSpeechRate(0.5 * (rate ?? speed.value));
      await e.setPitch(1.0);
      current.value = clean;
      speaking.value = true;
      // Arabic (Quran / dua): no markers, pausal form (waqf) on the last
      // word of each ayah or phrase, and a short silence between them.
      final parts = lang.startsWith('ar') ? ArabicTts.segments(text) : [clean];
      for (var p = 0; p < parts.length; p++) {
        for (final part in chunks(parts[p])) {
          if (_stopRequested) break;
          await e.speak(part);
        }
        if (_stopRequested) break;
        if (p < parts.length - 1) {
          await Future<void>.delayed(const Duration(milliseconds: 650));
        }
      }
      return null;
    } catch (_) {
      return 'Text-to-speech is not available on this device.'.tr;
    } finally {
      speaking.value = false;
      current.value = '';
    }
  }

  String _missingVoice(String lang) {
    final name = switch (lang.split('-').first) {
      'ar' => 'Arabic'.tr,
      'ur' => 'Urdu language'.tr,
      _ => 'English language'.tr,
    };
    return 'No @lang voice is installed. Open phone Settings → Accessibility → Text-to-speech → Speech Services by Google → Install voice data, and add @lang.'
        .trParams({'lang': name});
  }

  Future<void> stop() async {
    _stopRequested = true;
    try {
      await _tts?.stop();
    } catch (_) {}
    speaking.value = false;
    current.value = '';
  }

  @override
  void onClose() {
    stop();
    super.onClose();
  }
}
