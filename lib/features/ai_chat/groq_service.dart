import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../../core/i18n/l10n.dart';
import '../../core/services/settings_service.dart';

class ChatMessage {
  ChatMessage(this.role, this.content, {DateTime? at})
    : at = at ?? DateTime.now();
  final String role; // user | assistant
  String content;
  final DateTime at;

  Map<String, dynamic> toJson() => {
    'r': role,
    'c': content,
    't': at.millisecondsSinceEpoch,
  };

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
    j['r'] as String,
    j['c'] as String,
    at: DateTime.fromMillisecondsSinceEpoch(j['t'] as int? ?? 0),
  );
}

class GroqException implements Exception {
  GroqException(this.message, {this.status});
  final String message;
  final int? status;
  @override
  String toString() => message;
}

/// Groq (free tier) OpenAI-compatible chat API, with streaming.
/// Get a free key at https://console.groq.com/keys.
class GroqService extends GetxService {
  static const endpoint = 'https://api.groq.com/openai/v1/chat/completions';
  static const keyPref = 'groq_api_key';
  static const keyHint = 'gsk_…';
  static const modelPref = 'groq_model';

  /// No key ships with this public APK: every user enters their own free
  /// Groq key in Settings (stored only in this device's SharedPreferences).
  static const buildKey = '';

  /// Models tried in order; later ones are used if an earlier one is not
  /// available on the user's Groq account.
  static const models = <String, String>{
    'openai/gpt-oss-120b': 'GPT-OSS 120B (best answers)',
    'openai/gpt-oss-20b': 'GPT-OSS 20B (fastest)',
    'qwen/qwen3.8-27b': 'Qwen 3.8 27B',
    'llama-3.3-70b-versatile': 'Llama 3.3 70B',
    'llama-3.1-8b-instant': 'Llama 3.1 8B',
  };

  static GroqService get to => Get.isRegistered<GroqService>()
      ? Get.find<GroqService>()
      : Get.put(GroqService(), permanent: true);

  http.Client Function() clientFactory = http.Client.new;

  SettingsService get _s => Get.find<SettingsService>();

  /// The key the user saved in AI settings, if any.
  String get savedKey => Get.isRegistered<SettingsService>()
      ? (_s.prefs.getString(keyPref)?.trim() ?? '')
      : '';

  /// The user's own key wins; otherwise the key built into this APK
  /// (--dart-define=GROQ_API_KEY=..., never committed to the repo).
  String get apiKey => savedKey;

  bool get hasKey => apiKey.isNotEmpty;
  bool get usingBuildKey => false;

  Future<void> saveKey(String key) => _s.prefs.setString(keyPref, key.trim());

  String get model {
    final m = Get.isRegistered<SettingsService>()
        ? _s.prefs.getString(modelPref)
        : null;
    return m != null && models.containsKey(m) ? m : models.keys.first;
  }

  Future<void> saveModel(String m) => _s.prefs.setString(modelPref, m);

  static const systemPrompt = '''
You are "Noor", the AI guide inside the Al-Thaqalayn app for Shia Muslims (Quran, duas, ziyarat, Sahifa Sajjadiya, Nahj al-Balagha, Al-Kafi, the 14 Masumeen, the Islamic calendar, prayer times and Qibla).
- Answer questions about the Holy Quran (meaning, tafsir, context of revelation, words, recitation and tajweed), duas, ziyarat, hadith, history of the Ahlul Bayt (a), and Islamic practice, following the Shia Ithna-Ashari (Ja'fari) tradition while being respectful to all Muslims.
- Quote Quranic verses with their reference (Surah name, surah:ayah). Give the Arabic when helpful, then a translation. Never invent verses, hadith, or references; if you are not sure, say so clearly.
- For a fiqh ruling (halal/haram, wajib acts, khums, etc.) give the general position and advise the user to follow their own marja' taqlid's risala.
- Reply in the language the app tells you (the user's selected language). Use simple words for new learners. Keep answers focused: short paragraphs and bullet points, with headings only for long answers.
- If asked about something unrelated to Islam, you may help briefly and kindly.''';

  /// v1.4.0 (from SECOND v1.7.0): the app's selected UI language as a
  /// language code ('en', 'ur', 'ar', 'fa', 'hi', ...).
  static String get appLanguage {
    if (L10n.isUrdu) return 'ur';
    return (Get.locale?.languageCode ?? 'en').toLowerCase();
  }

  static const _languageNames = {
    'ar': 'Arabic',
    'fa': 'Persian (Farsi)',
    'hi': 'Hindi',
    'bn': 'Bengali',
    'id': 'Indonesian',
    'tr': 'Turkish',
    'fr': 'French',
    'es': 'Spanish',
    'ml': 'Malayalam',
  };

  /// v1.4.0 (from SECOND v1.7.0): the instruction that makes the whole
  /// answer use the selected language. Arabic source text (Quran, dua,
  /// ziyarat) is never translated in place: it is quoted as is, and its
  /// explanation follows in the selected language.
  static String languageInstruction(String language) {
    final code = language.split(RegExp('[-_]')).first.toLowerCase();
    switch (code) {
      case 'ur':
        return 'LANGUAGE: The user selected Urdu (اردو). Write your entire answer in natural, fluent Urdu in the Urdu script, including headings, explanations, translations of meaning and guidance, even if the question or the app\'s library text is in English. Do not answer in English or Roman Urdu. Keep any Arabic Quran, dua or ziyarat text exactly as the original Arabic (do not change or transliterate it), then explain it in Urdu. Names and references (e.g. surah:ayah) may stay as they are.';
      case 'ar':
        return 'LANGUAGE: The user selected Arabic. Write your entire answer in Arabic. Quote Quran, dua and ziyarat text exactly as the original.';
      case 'en':
        return 'LANGUAGE: The user selected English. Write your entire answer in clear, simple English, even if the question is written in another language. Keep any Arabic Quran, dua or ziyarat text exactly as the original Arabic, then explain it in English.';
      default:
        final name = _languageNames[code] ?? 'English';
        return 'LANGUAGE: The user selected $name. Write your entire answer in $name, even if the question or the app\'s library text is in English. Keep any Arabic Quran, dua or ziyarat text exactly as the original Arabic, then explain it in $name.';
    }
  }

  /// Streams the assistant reply token by token, in [language] (default:
  /// the app's selected language).
  Stream<String> streamChat(
    List<ChatMessage> history, {
    String? context,
    String? language,
  }) async* {
    final lang = language ?? appLanguage;
    if (!hasKey) {
      throw GroqException(
        'Add your free Groq API key in AI settings to start chatting.'.tr,
      );
    }
    final order = [model, ...models.keys.where((m) => m != model)];
    GroqException? last;
    for (final m in order) {
      try {
        yield* _stream(m, history, context: context, language: lang);
        return;
      } on GroqException catch (e) {
        last = e;
        // Only fall back when the model itself is unavailable.
        final modelProblem =
            e.status == 404 ||
            (e.status == 400 && e.message.toLowerCase().contains('model'));
        if (!modelProblem) rethrow;
      }
    }
    throw last ?? GroqException('No AI model is available right now.'.tr);
  }

  static Map<String, dynamic> buildBody(
    String model,
    List<ChatMessage> history, {
    String? context,
    String? language,
  }) {
    final recent = history.length > 16
        ? history.sublist(history.length - 16)
        : history;
    final rule = {
      'role': 'system',
      'content': languageInstruction(language ?? 'en'),
    };
    final msgs = <Map<String, String>>[
      {'role': 'system', 'content': systemPrompt},
      rule,
      if (context != null && context.isNotEmpty)
        {
          'role': 'system',
          'content':
              'Text from the app\'s offline library that may help (quote it exactly if you use it):\n$context',
        },
      for (var i = 0; i < recent.length; i++) ...[
        // The language rule again right before the newest message, where
        // the model weighs it most (earlier English turns, or English
        // library text, no longer pull the answer into English).
        if (i == recent.length - 1 && recent.length > 1) rule,
        {'role': recent[i].role, 'content': recent[i].content},
      ],
    ];
    final isGptOss = model.startsWith('openai/gpt-oss');
    return {
      'model': model,
      'messages': msgs,
      'stream': true,
      'temperature': 0.5,
      'max_completion_tokens': 2048,
      if (isGptOss) 'include_reasoning': false,
      if (isGptOss) 'reasoning_effort': 'low',
      if (model.startsWith('qwen/')) 'reasoning_effort': 'none',
    };
  }

  /// Parses one SSE line; returns the text delta or null.
  static String? parseSseLine(String line) {
    final l = line.trim();
    if (!l.startsWith('data:')) return null;
    final data = l.substring(5).trim();
    if (data.isEmpty || data == '[DONE]') return null;
    try {
      final j = jsonDecode(data) as Map<String, dynamic>;
      final choices = j['choices'] as List?;
      if (choices == null || choices.isEmpty) return null;
      final delta = (choices.first as Map)['delta'] as Map?;
      return delta?['content'] as String?;
    } catch (_) {
      return null;
    }
  }

  Stream<String> _stream(
    String model,
    List<ChatMessage> history, {
    String? context,
    String? language,
  }) async* {
    final client = clientFactory();
    try {
      final req = http.Request('POST', Uri.parse(endpoint))
        ..headers.addAll({
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
          'Accept': 'text/event-stream',
        })
        ..body = jsonEncode(
          buildBody(model, history, context: context, language: language),
        );
      final http.StreamedResponse res;
      try {
        res = await client.send(req).timeout(const Duration(seconds: 30));
      } on TimeoutException {
        throw GroqException('The AI server took too long. Try again.'.tr);
      } catch (_) {
        throw GroqException(
          'No internet connection. The AI chat needs internet; the rest of the app works offline.'
              .tr,
        );
      }
      if (res.statusCode != 200) {
        final body = await res.stream.bytesToString();
        throw GroqException(
          _errorText(res.statusCode, body),
          status: res.statusCode,
        );
      }
      var buffer = '';
      await for (final chunk in res.stream.transform(utf8.decoder)) {
        buffer += chunk;
        var nl = buffer.indexOf('\n');
        while (nl >= 0) {
          final line = buffer.substring(0, nl);
          buffer = buffer.substring(nl + 1);
          final t = parseSseLine(line);
          if (t != null && t.isNotEmpty) yield t;
          nl = buffer.indexOf('\n');
        }
      }
      final t = parseSseLine(buffer);
      if (t != null && t.isNotEmpty) yield t;
    } finally {
      client.close();
    }
  }

  static String _errorText(int status, String body) {
    String? msg;
    try {
      msg = ((jsonDecode(body) as Map)['error'] as Map?)?['message'] as String?;
    } catch (_) {}
    return switch (status) {
      401 => 'Your Groq API key was rejected. Check it in AI settings.'.tr,
      429 =>
        'The free Groq limit was reached for now. Please wait a minute and try again.'
            .tr,
      _ =>
        msg ??
            'The AI service returned an error (@code).'.trParams({
              'code': '$status',
            }),
    };
  }

  /// Quick check that the key works (used by "Test key").
  Future<String?> testKey() async {
    try {
      final buf = StringBuffer();
      await for (final t in streamChat([ChatMessage('user', 'Say: Salam')])) {
        buf.write(t);
        if (buf.length > 4) break;
      }
      return null;
    } on GroqException catch (e) {
      return e.message;
    }
  }
}
