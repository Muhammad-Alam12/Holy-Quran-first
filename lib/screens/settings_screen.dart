import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quran_app/providers/settings_provider.dart';
import 'package:quran_app/providers/jafari_prayer_time_controller.dart';
import 'package:quran_app/ad_manager/banner_ads.dart';
import 'package:quran_app/ad_manager/banner_ui.dart';
import 'package:quran_app/ad_manager/controller_ads.dart';
import 'package:quran_app/ad_manager/ads_remote_config.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:quran_app/data/quran_translations.dart';
import 'package:quran_app/l10n/app_localizations.dart';
import 'package:quran_app/widgets/location_picker_sheet.dart';
import 'package:quran_app/widgets/quran_translation_sheet.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  /// UI languages, each shown in its own script.
  static const Map<String, String> uiLanguages = {
    'en': 'English',
    'ur': 'اردو',
    'ar': 'العربية',
    'fa': 'فارسی',
    'hi': 'हिन्दी',
    'bn': 'বাংলা',
    'id': 'Bahasa Indonesia',
    'tr': 'Türkçe',
    'fr': 'Français',
    'ml': 'മലയാളം',
  };

  late BannerAdManager _bannerManager;

  @override
  void initState() {
    super.initState();

    _bannerManager = Provider.of<BannerAdManager>(context, listen: false);
    _bannerManager.loadBannerAd();
  }

  @override
  void dispose() {
    _bannerManager.disposeBannerAd();
    super.dispose();
  }

  Future<void> _launchUrl(String url) async {
    if (url.isEmpty) return;
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      debugPrint('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final interAdController = Provider.of<InterAdController>(context, listen: false);
    final l = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.settings, style: TextStyle(fontSize: 20)),
        backgroundColor: const Color(0xFFFDF6E3),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: 24),
          onPressed: () {
            interAdController.onTapped();
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, settings, child) {
          return Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    SwitchListTile(
                      title: Text(l.showTranslation, style: TextStyle(fontSize: 16)),
                      value: settings.showTranslation,
                      onChanged: (value) {
                        settings.toggleTranslation(value);
                        interAdController.onTapped();
                      },
                    ),

                    Divider(height: 1),
                    ListTile(
                      title: Text(l.arabicFont, style: TextStyle(fontSize: 16)),
                      subtitle: Text(settings.arabicFont, style: TextStyle(fontSize: 14)),
                      trailing: DropdownButton<String>(
                        value: settings.arabicFonts.contains(settings.arabicFont) ? settings.arabicFont : 'Amiri',
                        style: TextStyle(fontSize: 14, color: Colors.black),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            settings.setArabicFont(newValue);
                            interAdController.onTapped();
                          }
                        },
                        items: settings.arabicFonts.map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                      ),
                    ),
                    Divider(height: 1),
                    ListTile(
                      title: Text(l.translationFont, style: TextStyle(fontSize: 16)),
                      subtitle: Text(settings.translationFont, style: TextStyle(fontSize: 14)),
                      trailing: DropdownButton<String>(
                        value: settings.translationFonts.contains(settings.translationFont) ? settings.translationFont : 'Gentium Plus',
                        style: TextStyle(fontSize: 14, color: Colors.black),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            settings.setTranslationFont(newValue);
                            interAdController.onTapped();
                          }
                        },
                        items: settings.translationFonts.map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                      ),
                    ),
                    Divider(height: 1),
                    ListTile(
                      title: Text(l.translationLanguage, style: TextStyle(fontSize: 16)),
                      subtitle: Text(
                        [settings.quranTranslation, ...settings.extraTranslationIds.map(QuranTranslations.resolve)]
                            .map((t) => '${t.languageName} – ${t.translator}')
                            .join('\n'),
                        style: TextStyle(fontSize: 14),
                      ),
                      trailing: Icon(Icons.arrow_drop_down),
                      onTap: () {
                        showQuranTranslationSheet(context);
                        interAdController.onTapped();
                      },
                    ),
                    Divider(height: 1),
                    ListTile(
                      title: Text(l.appLanguage, style: TextStyle(fontSize: 16)),
                      subtitle: Text(uiLanguages[settings.appLocale] ?? l.systemDefault, style: TextStyle(fontSize: 14)),
                      trailing: DropdownButton<String>(
                        value: uiLanguages.containsKey(settings.appLocale) ? settings.appLocale : '',
                        style: TextStyle(fontSize: 14, color: Colors.black),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            settings.setAppLocale(newValue);
                            interAdController.onTapped();
                          }
                        },
                        items: [
                          DropdownMenuItem<String>(value: '', child: Text(l.systemDefault)),
                          ...uiLanguages.entries.map<DropdownMenuItem<String>>((entry) {
                            return DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            );
                          }),
                        ],
                      ),
                    ),
                    Divider(height: 1),
                    Consumer<PrayerTimesProvider>(
                      builder: (context, prayer, _) => ListTile(
                        title: Text(l.location, style: TextStyle(fontSize: 16)),
                        subtitle: Text(prayer.hasLocation ? prayer.locationLabel : l.locationNotSet, style: TextStyle(fontSize: 14)),
                        trailing: Icon(Icons.location_on_outlined),
                        onTap: () {
                          showLocationPicker(context);
                          interAdController.onTapped();
                        },
                      ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: Text(l.enableAzan, style: TextStyle(fontSize: 16)),
                      subtitle: Text(l.enableAzanSubtitle, style: TextStyle(fontSize: 12)),
                      value: settings.isAzanEnabled,
                      onChanged: (value) {
                        settings.toggleAzan(value);
                        Provider.of<PrayerTimesProvider>(context, listen: false).initialize();
                        interAdController.onTapped();
                      },
                    ),

                    SwitchListTile(
                      title: Text(l.eventNotifications, style: TextStyle(fontSize: 16)),
                      subtitle: Text(l.eventNotificationsSubtitle, style: TextStyle(fontSize: 12)),
                      value: settings.isEventNotificationEnabled,
                      onChanged: (value) {
                        settings.toggleEventNotifications(value);
                        interAdController.onTapped();
                      },
                    ),
                    Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.description, size: 24),
                      title: Text(l.termsAndConditions, style: TextStyle(fontSize: 16)),
                      onTap: () {
                        _launchUrl(Config.trem);
                      },
                    ),
                    ListTile(
                      leading: Icon(Icons.privacy_tip, size: 24),
                      title: Text(l.privacyPolicy, style: TextStyle(fontSize: 16)),
                      onTap: () {
                        _launchUrl(Config.privacyUrl);
                      },
                    ),
                  ],
                ),
              ),
              bannerAdWidget(context),
              SizedBox(height: 40)
            ],
          );
        },
      ),
    );
  }
}
