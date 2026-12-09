import 'package:flutter/widgets.dart';

/// One interface language.
class AppLanguage {
  const AppLanguage(this.code, this.nativeName, this.locale, {this.rtl = false});

  /// ISO 639-1 code stored in settings (`ur`).
  final String code;

  /// The language's name in its own script, as shown in the selector.
  final String nativeName;
  final Locale locale;
  final bool rtl;
}

/// v1.2.0: the 11 interface languages (the Quran translation languages plus
/// Arabic). Urdu, Arabic and Persian are right-to-left; Flutter's
/// GlobalWidgetsLocalizations gives every screen RTL Directionality.
class AppLocales {
  AppLocales._();

  static const english = Locale('en', 'US');
  static const urdu = Locale('ur', 'PK');

  static const languages = <AppLanguage>[
    AppLanguage('en', 'English', english),
    AppLanguage('ur', 'اردو', urdu, rtl: true),
    AppLanguage('ar', 'العربية', Locale('ar', 'SA'), rtl: true),
    AppLanguage('fa', 'فارسی', Locale('fa', 'IR'), rtl: true),
    AppLanguage('hi', 'हिन्दी', Locale('hi', 'IN')),
    AppLanguage('bn', 'বাংলা', Locale('bn', 'BD')),
    AppLanguage('id', 'Bahasa Indonesia', Locale('id', 'ID')),
    AppLanguage('tr', 'Türkçe', Locale('tr', 'TR')),
    AppLanguage('fr', 'Français', Locale('fr', 'FR')),
    AppLanguage('es', 'Español', Locale('es', 'ES')),
    AppLanguage('ml', 'മലയാളം', Locale('ml', 'IN')),
  ];

  static final List<Locale> supported = [for (final l in languages) l.locale];

  static AppLanguage byCode(String? code) => languages.firstWhere(
    (l) => l.code == code,
    orElse: () => languages.first,
  );

  static bool isSupported(String? code) =>
      languages.any((l) => l.code == code);

  static const rtlCodes = {'ur', 'ar', 'fa'};
}
