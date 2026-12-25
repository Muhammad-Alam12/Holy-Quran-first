// v1.2.0: FIRST's identity (com.al_thaqalayn) on the Tawalla architecture.

/// App identity: the one place the app's name and version are defined.
/// Used by the app title, the splash screen, onboarding, About, share text
/// and the contact e-mail subject (Android/iOS launcher labels carry the
/// same name in android/app/src/main/res/values*/strings.xml and
/// ios/Runner/Info.plist; test/v131_test.dart checks they agree).
class AppInfo {
  AppInfo._();

  /// Display name (Latin script), used with the English UI.
  static const String name = 'Shia Quran and Dua App';

  /// Display name in Arabic script (also used with the Urdu UI).
  static const String nameArabic = 'شیعہ قرآن اور دعا ایپ';

  /// Brand name used in About and the store listing.
  static const String brand = 'Al-Thaqalayn';

  /// What the name means.
  static const String nameMeaning =
      'The Two Weighty Things: the Book of Allah and the Ahl al-Bayt (peace be upon them)';

  static const String version = '1.5.1';
  static const int buildNumber = 10;
  static const String contactEmail = 'muhammadalamrush044@gmail.com';

  /// Google Play listing.
  static const String downloadUrl =
      'https://play.google.com/store/apps/details?id=com.al_thaqalayn';
}
