import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:quran_app/features/legal/legal_links.dart';
import 'package:quran_app/features/legal/legal_pages.dart';
import 'package:quran_app/first/ad_manager/ads_remote_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/l10n_probe.dart';

/// v1.5.0: Privacy Policy and Terms open the web pages whose links are kept
/// in Firebase (`privacyUrl`, `trem`), cached on the phone; the bundled
/// pages are only the last resort.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.flutter.io/url_launcher');
  final launched = <String>[];
  var launchResult = true;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Config.privacyUrl = '';
    Config.trem = '';
    launched.clear();
    launchResult = true;
    _mockLauncher(channel, launched, () => launchResult);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    Config.privacyUrl = '';
    Config.trem = '';
  });

  test('only http(s) links with a host count', () {
    expect(LegalLinks.isWebLink('https://sites.google.com/view/x'), isTrue);
    expect(LegalLinks.isWebLink(' http://example.com/p '), isTrue);
    expect(LegalLinks.isWebLink(''), isFalse);
    expect(LegalLinks.isWebLink(null), isFalse);
    expect(LegalLinks.isWebLink('privacy policy'), isFalse);
    expect(LegalLinks.isWebLink('mailto:a@b.c'), isFalse);
    expect(LegalLinks.isWebLink('https://'), isFalse);
  });

  test('Firebase values are used and cached under their own keys', () async {
    Config.privacyUrl = 'https://sites.google.com/view/p';
    Config.trem = 'https://sites.google.com/view/t';
    expect(
      await LegalLinks.url(LegalLink.privacy),
      'https://sites.google.com/view/p',
    );
    expect(
      await LegalLinks.url(LegalLink.terms),
      'https://sites.google.com/view/t',
    );
    await LegalLinks.remember();
    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getString(LegalLinks.privacyCacheKey),
      'https://sites.google.com/view/p',
    );
    expect(
      prefs.getString(LegalLinks.termsCacheKey),
      'https://sites.google.com/view/t',
    );
  });

  test('cached links are used when Firebase gave nothing', () async {
    SharedPreferences.setMockInitialValues({
      LegalLinks.privacyCacheKey: 'https://example.com/privacy',
    });
    expect(
      await LegalLinks.url(LegalLink.privacy),
      'https://example.com/privacy',
    );
    expect(await LegalLinks.url(LegalLink.terms), isNull);
  });

  test('a placeholder value in Firebase is ignored', () async {
    Config.trem = 'TODO';
    expect(await LegalLinks.url(LegalLink.terms), isNull);
    await LegalLinks.remember();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(LegalLinks.termsCacheKey), isNull);
  });

  testWidgets('open() launches the browser when a link is known', (t) async {
    Config.privacyUrl = 'https://sites.google.com/view/p';
    await t.pumpWidget(const GetMaterialApp(home: SizedBox()));
    await t.runAsync(() => LegalLinks.open(LegalLink.privacy));
    await t.pump();
    expect(launched, ['https://sites.google.com/view/p']);
    expect(find.byType(PrivacyPolicyPage), findsNothing);
  });

  testWidgets('open() shows the bundled page when no link is known', (t) async {
    mockPlatform();
    await t.runAsync(() => bootAll(lang: 'en'));
    _mockLauncher(channel, launched, () => launchResult);
    await t.pumpWidget(probeApp());
    await settleFor(t, frames: 6);
    // Not awaited: Get.to completes only when the page is popped.
    LegalLinks.open(LegalLink.terms).ignore();
    await settleFor(t, frames: 16);
    expect(launched, isEmpty);
    expect(find.byType(TermsPage), findsOneWidget);
    Get.back();
    await settleFor(t, frames: 8);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 3));
  });
}

void _mockLauncher(
  MethodChannel channel,
  List<String> launched,
  bool Function() result,
) {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'launch') {
          launched.add((call.arguments as Map)['url'] as String);
          return result();
        }
        if (call.method == 'canLaunch') return true;
        return null;
      });
}
