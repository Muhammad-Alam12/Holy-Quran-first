import 'package:quran_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:quran_app/screens/settings_screen.dart';
import 'package:quran_app/screens/tabs/surah_list_tab.dart';
import 'package:quran_app/screens/tabs/juz_list_tab.dart';

import 'package:provider/provider.dart';
import 'package:quran_app/ad_manager/controller_ads.dart';
import '../rescoures/appcolor.dart';

class QuranTabsScreen extends StatelessWidget {
  const QuranTabsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context).holyQuran, style: TextStyle(fontSize: 20)),
          centerTitle: true,
          backgroundColor: Appcolor.appbarbg,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, size: 24),
            onPressed: () {
              Provider.of<InterAdController>(context, listen: false).onTapped();
              Navigator.pop(context);
            },
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.settings, size: 24),
              onPressed: () {
                Provider.of<InterAdController>(context, listen: false).onTapped();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SettingsScreen()),
                );
              },
            ),
          ],
          bottom: TabBar(
            labelColor: Colors.black,
            unselectedLabelColor: Colors.black87,
            labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            unselectedLabelStyle: TextStyle(fontSize: 14),
            tabs: [
              Tab(text: AppLocalizations.of(context).tabSurah),
              Tab(text: AppLocalizations.of(context).tabParah),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            SurahListTab(),
            JuzListTab(),
          ],
        ),
      ),
    );
  }
}
