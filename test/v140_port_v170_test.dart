import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:quran_app/core/services/settings_service.dart';
import 'package:quran_app/core/services/tts_service.dart';
import 'package:quran_app/core/widgets/speak_sheet.dart';
import 'package:quran_app/features/ai_chat/groq_service.dart';
import 'package:quran_app/features/library/library.dart';
import 'package:quran_app/features/tasbeeh/tasbeeh_controller.dart';

/// v1.4.0: the SECOND v1.7.0 features ported to FIRST (AI language, TTS
/// pause / resume, double-save guards, Nahj / Kafi catalogue). SECOND's
/// ads tests are not ported: FIRST keeps its own ads (lib/first/ad_manager).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AI answers in the selected language', () {
    final history = [ChatMessage('user', 'Explain Dua Kumayl')];

    test('Urdu: the whole answer in Urdu, Arabic kept as is', () {
      final b = GroqService.buildBody(
        'openai/gpt-oss-120b',
        history,
        language: 'ur',
      );
      final msgs = (b['messages'] as List).cast<Map<String, String>>();
      final rules = msgs.where((m) => m['content']!.startsWith('LANGUAGE:'));
      expect(rules, isNotEmpty);
      expect(rules.first['content'], contains('Urdu'));
      expect(rules.first['content'], contains('اردو'));
      expect(rules.first['content'], contains('original Arabic'));
      expect(msgs.last['content'], 'Explain Dua Kumayl');
    });

    test('English: the whole answer in English', () {
      final b = GroqService.buildBody(
        'llama-3.3-70b-versatile',
        history,
        language: 'en',
      );
      final rule = (b['messages'] as List).cast<Map<String, String>>()[1];
      expect(rule['content'], contains('English'));
      expect(rule['content'], isNot(contains('اردو')));
    });

    test('the rule is repeated right before the newest message', () {
      final b = GroqService.buildBody('m', [
        ChatMessage('user', 'What is Ziyarat Ashura?'),
        ChatMessage('assistant', 'It is a ziyarat of Imam Husayn (a).'),
        ChatMessage('user', 'اور اس کی فضیلت؟'),
      ], language: 'ur');
      final msgs = (b['messages'] as List).cast<Map<String, String>>();
      expect(msgs[msgs.length - 2]['role'], 'system');
      expect(msgs[msgs.length - 2]['content'], startsWith('LANGUAGE:'));
      expect(msgs.last['content'], 'اور اس کی فضیلت؟');
    });

    test('Arabic source text in the question is sent unchanged', () {
      const arabic = 'اللَّهُمَّ إِنِّي أَسْأَلُكَ بِرَحْمَتِكَ';
      final b = GroqService.buildBody(
        'm',
        [ChatMessage('user', 'Meaning of $arabic')],
        context: 'Dua Kumayl — $arabic',
        language: 'ur',
      );
      final text = jsonEncode(b);
      expect(text, contains(arabic));
    });

    test('the app language picks the instruction', () {
      Get.locale = const Locale('ur', 'PK');
      expect(GroqService.appLanguage, 'ur');
      Get.locale = const Locale('en', 'US');
      expect(GroqService.appLanguage, 'en');
    });

    for (final (lang, word) in [('ur', 'Urdu'), ('en', 'English')]) {
      test('the request to Groq carries the $word rule', () async {
        Get.reset();
        SharedPreferences.setMockInitialValues({
          GroqService.keyPref: 'test-key',
        });
        await Get.putAsync<SettingsService>(() => SettingsService().init());
        late Map<String, dynamic> sent;
        late http.BaseRequest req;
        final g = GroqService()
          ..clientFactory = () => MockClient.streaming((r, body) async {
            req = r;
            sent =
                jsonDecode(await body.bytesToString()) as Map<String, dynamic>;
            return http.StreamedResponse(
              Stream.value(
                utf8.encode(
                  'data: {"choices":[{"delta":{"content":"ok"}}]}\n\ndata: [DONE]\n',
                ),
              ),
              200,
            );
          });
        final out = await g.streamChat(history, language: lang).join();
        expect(out, 'ok');
        expect(req.url.toString(), GroqService.endpoint);
        expect(req.headers['Authorization'], 'Bearer test-key');
        final msgs = (sent['messages'] as List).cast<Map<String, dynamic>>();
        expect(
          msgs.any(
            (m) =>
                '${m['content']}'.startsWith('LANGUAGE:') &&
                '${m['content']}'.contains(word),
          ),
          isTrue,
        );
      });
    }

    test('every FIRST UI language gets its own language rule', () {
      for (final (code, name) in [
        ('fa', 'Persian'),
        ('hi', 'Hindi'),
        ('bn', 'Bengali'),
        ('id', 'Indonesian'),
        ('tr', 'Turkish'),
        ('fr', 'French'),
        ('es', 'Spanish'),
        ('ml', 'Malayalam'),
      ]) {
        final rule = GroqService.languageInstruction(code);
        expect(rule, startsWith('LANGUAGE:'), reason: code);
        expect(rule, contains(name), reason: code);
        expect(rule, contains('original Arabic'), reason: code);
      }
      Get.locale = const Locale('fa', 'IR');
      expect(GroqService.appLanguage, 'fa');
      Get.locale = const Locale('en', 'US');
    });

    test('no Groq key is written in the source', () {
      for (final f in Directory('lib').listSync(recursive: true)) {
        if (f is! File || !f.path.endsWith('.dart')) continue;
        expect(
          RegExp(r'gsk_[A-Za-z0-9]{20,}').hasMatch(f.readAsStringSync()),
          isFalse,
          reason: f.path,
        );
      }
    });
  });

  group('Text to speech controls', () {
    testWidgets('pause and resume buttons while reading', (t) async {
      Get.reset();
      final tts = TtsService.to;
      await t.pumpWidget(const GetMaterialApp(home: Scaffold()));
      showSpeakSheet(
        title: 'Dua',
        items: const [SpeakItem('Listen', 'بِسْمِ ٱللَّهِ', language: 'ar-SA')],
      );
      await t.pumpAndSettle();
      expect(find.byKey(const Key('tts-pause')), findsNothing);
      tts.speaking.value = true;
      await t.pump();
      expect(find.byKey(const Key('tts-pause')), findsOneWidget);
      expect(find.byKey(const Key('tts-stop')), findsOneWidget);
      tts.speaking.value = false;
      tts.paused.value = true;
      await t.pump();
      expect(find.byKey(const Key('tts-resume')), findsOneWidget);
      tts.paused.value = false;
      await t.pump();
      expect(find.byKey(const Key('tts-resume')), findsNothing);
    });

    test('pause / resume do nothing when nothing is playing', () async {
      final tts = TtsService();
      await tts.pause();
      expect(tts.paused.value, isFalse);
      expect(await tts.resume(), isNull);
    });

    test('long text is split; the Arabic itself is not changed', () {
      final arabic = List.filled(300, 'سُبْحَانَ اللَّهِ').join(' ');
      final parts = TtsService.chunks(arabic, max: 400);
      expect(parts.every((p) => p.length <= 400), isTrue);
      expect(parts.join(' '), arabic);
    });
  });

  group('Alarm and tasbeeh saves', () {
    test('a custom tasbeeh is saved once and kept', () async {
      Get.reset();
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final c = TasbeehController(prefs: prefs, hapticsEnabled: false)
        ..onInit();
      final p = await c.addCustom('Ya Ali', 'يا علي', 100);
      expect(c.custom.single.id, p.id);
      expect(c.presetId.value, p.id);
      final again = TasbeehController(prefs: prefs, hapticsEnabled: false)
        ..onInit();
      expect(again.custom.single.name, 'Ya Ali');
    });
  });

  group('Islamic book catalogue', () {
    setUp(() async {
      Get.reset();
      SharedPreferences.setMockInitialValues({});
      await Get.putAsync<SettingsService>(() => SettingsService().init());
    });

    test('Nahj al-Balagha and al-Kafi load with their content', () async {
      final lib = LibraryService().init();
      final nahj = await lib.nahj();
      expect(nahj, isNotEmpty);
      expect(nahj.values.expand((e) => e), isNotEmpty);
      final kafi = await lib.kafi();
      expect(kafi, isNotEmpty);
      expect(kafi.expand((v) => v.$2), isNotEmpty);
    });

    test('saving a library page is kept', () async {
      final lib = Get.put(LibraryService().init());
      await lib.toggleBookmark('nahj:1');
      expect(lib.isBookmarked('nahj:1'), isTrue);
      await lib.toggleBookmark('nahj:1');
      expect(lib.isBookmarked('nahj:1'), isFalse);
    });
  });
}
