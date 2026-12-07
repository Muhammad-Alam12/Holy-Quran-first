import 'package:quran_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:quran_app/providers/dua2_provider.dart';
import 'package:quran_app/providers/settings_provider.dart';
import 'package:quran_app/rescoures/appcolor.dart';
import 'package:quran_app/screens/other_dua2_detail_screen.dart';
import 'package:quran_app/widgets/dua_daywise_chrome.dart';

class FamousDuasScreen extends StatelessWidget {
  const FamousDuasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<Dua2Provider, SettingsProvider>(
      builder: (context, duaProvider, settings, _) {
        final isUrdu = settings.language == 'ur';
        final duas = duaProvider.otherDuas;

        final hubTitle = isUrdu ? 'مشہور دعائیں' : AppLocalizations.of(context).famousDuas;

        return Scaffold(
          backgroundColor: Appcolor.bg,
          body: duas.isEmpty
              ? CustomScrollView(
                  slivers: [
                    buildDuaDaywiseHubSliverAppBar(
                      context: context,
                      isUrdu: isUrdu,
                      settings: settings,
                      titleText: hubTitle,
                      heroIcon: Icons.stars_rounded,
                    ),
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: CircularProgressIndicator(color: Appcolor.goldAccent)),
                    ),
                  ],
                )
              :
          CustomScrollView(
                  slivers: [
                    buildDuaDaywiseHubSliverAppBar(
                      context: context,
                      isUrdu: isUrdu,
                      settings: settings,
                      titleText: hubTitle,
                      heroIcon: Icons.stars_rounded,
                    ),
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final collection = duas[index];
                          return _buildListCard(context, collection, isUrdu, index);
                        },
                        childCount: duas.length,
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildListCard(BuildContext context, OtherDua2Collection collection, bool isUrdu, int index) {
    return Directionality(
      textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFF8F3E7), Color(0xFFF1E4C8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.brown.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ListTile(
          minTileHeight: 60,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xFF8D6E63), Color(0xFF5D4037)],
              ),
            ),
            child: CircleAvatar(
              radius: 22,
              backgroundColor: Colors.transparent,
              child: Text(
                '${index + 1}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
          ),
          title: Text(
            isUrdu
                ? (collection.titleUrdu.trim().isNotEmpty
                    ? collection.titleUrdu
                    : collection.title)
                : collection.title,
            textAlign: isUrdu ? TextAlign.right : TextAlign.left,
            style: isUrdu
                ? GoogleFonts.notoNastaliqUrdu(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.brown[900],
                    height: 2.0,
                  )
                : GoogleFonts.playfairDisplay(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.brown[900],
                  ),
          ),
          trailing: Icon(
            Icons.arrow_forward_ios_rounded,
            size: 16,
            color: Colors.brown[600],
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => OtherDua2DetailScreen(collection: collection)),
            );
          },
        ),
      ),
    );
  }
}
