import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quran_app/providers/settings_provider.dart';
import 'package:quran_app/providers/jafari_prayer_time_controller.dart';
import 'package:quran_app/ad_manager/banner_ads.dart';
import 'package:quran_app/ad_manager/banner_ui.dart';
import 'package:quran_app/ad_manager/controller_ads.dart';
import 'package:quran_app/ad_manager/ads_remote_config.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final Map<String, String> languages = const {
    'en': 'English',
    'bn': 'Bengali',
    'es': 'Spanish',
    'fr': 'French',
    'id': 'Indonesian',
    'ru': 'Russian',
    'sv': 'Swedish',
    'tr': 'Turkish',
    'ur': 'Urdu',
    'zh': 'Chinese',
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

    return Scaffold(
      appBar: AppBar(
        title: Text('Settings', style: TextStyle(fontSize: 20)),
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
                      title: Text('Show Translation', style: TextStyle(fontSize: 16)),
                      value: settings.showTranslation,
                      onChanged: (value) {
                        settings.toggleTranslation(value);
                        interAdController.onTapped();
                      },
                    ),

                    Divider(height: 1),
                    ListTile(
                      title: Text('Arabic Font', style: TextStyle(fontSize: 16)),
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
                      title: Text('Translation Font', style: TextStyle(fontSize: 16)),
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
                      title: Text('Translation Language', style: TextStyle(fontSize: 16)),
                      subtitle: Text(languages[settings.language] ?? settings.language, style: TextStyle(fontSize: 14)),
                      trailing: DropdownButton<String>(
                        value: languages.containsKey(settings.language) ? settings.language : 'en',
                        style: TextStyle(fontSize: 14, color: Colors.black),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            settings.setLanguage(newValue);
                            interAdController.onTapped();
                          }
                        },
                        items: languages.entries.map<DropdownMenuItem<String>>((entry) {
                          return DropdownMenuItem<String>(
                            value: entry.key,
                            child: Text(entry.value),
                          );
                        }).toList(),
                      ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('Enable Azan (Prayer Alarm)', style: TextStyle(fontSize: 16)),
                      subtitle: const Text('Auto-play Azan at prayer times', style: TextStyle(fontSize: 12)),
                      value: settings.isAzanEnabled,
                      onChanged: (value) {
                        settings.toggleAzan(value);
                        Provider.of<PrayerTimesProvider>(context, listen: false).initialize();
                        interAdController.onTapped();
                      },
                    ),

                    SwitchListTile(
                      title: const Text('Islamic Event Notifications', style: TextStyle(fontSize: 16)),
                      subtitle: const Text('Get notified of upcoming events', style: TextStyle(fontSize: 12)),
                      value: settings.isEventNotificationEnabled,
                      onChanged: (value) {
                        settings.toggleEventNotifications(value);
                        interAdController.onTapped();
                      },
                    ),
                    Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.description, size: 24),
                      title: Text('Terms and Conditions', style: TextStyle(fontSize: 16)),
                      onTap: () {
                        _launchUrl(Config.trem);
                      },
                    ),
                    ListTile(
                      leading: Icon(Icons.privacy_tip, size: 24),
                      title: Text('Privacy Policy', style: TextStyle(fontSize: 16)),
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
