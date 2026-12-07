import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/l10n/app_localizations.dart';

void main() {
  const codes = ['en', 'ur', 'ar', 'fa', 'hi', 'bn', 'id', 'tr', 'fr', 'ml'];

  test('All 10 ARB files define exactly the English keys', () {
    Set<String> keys(String c) => (json.decode(File('lib/l10n/app_$c.arb').readAsStringSync()) as Map<String, dynamic>)
        .keys
        .where((k) => !k.startsWith('@'))
        .toSet();
    final en = keys('en');
    for (final c in codes) {
      expect(keys(c), en, reason: c);
    }
  });

  test('Supported locales are the 10 UI languages', () {
    expect(AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet(), codes.toSet());
  });

  for (final c in codes) {
    testWidgets('Locale $c loads, has Material localizations and correct direction', (tester) async {
      late AppLocalizations l;
      late TextDirection dir;
      await tester.pumpWidget(MaterialApp(
        locale: Locale(c),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(builder: (context) {
          l = AppLocalizations.of(context);
          dir = Directionality.of(context);
          return Text(l.appTitle);
        }),
      ));
      await tester.pumpAndSettle();
      expect(l.localeName, c);
      expect(l.appTitle.isNotEmpty, isTrue);
      expect(dir, ['ur', 'ar', 'fa'].contains(c) ? TextDirection.rtl : TextDirection.ltr);
    });
  }
}
