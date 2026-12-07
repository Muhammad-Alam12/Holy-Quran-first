import 'package:quran_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:quran_app/models/hijri_date.dart';
import 'package:quran_app/models/islamic_event.dart';
import 'package:quran_app/providers/settings_provider.dart';
import 'package:quran_app/rescoures/appcolor.dart';
import 'package:quran_app/widgets/home/prayer_carousel.dart';
import 'package:quran_app/widgets/home/quick_access_grid.dart';
import 'package:quran_app/ad_manager/banner_ads.dart';
import 'package:quran_app/ad_manager/banner_ui.dart';
import 'calander.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Appcolor.bg,
      body: Stack(
        children: [
          // Background Pattern
          Positioned.fill(
            child: Opacity(
              opacity: 0.15,
              child: Image.asset(
                'assets/home_bg.png',
                fit: BoxFit.cover,
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                   _buildAppBar(context),
                  const SizedBox(height: 10),
                  const PrayerCarousel(),
                  const SizedBox(height: 24),
                  const QuickAccessGrid(),
                  const SizedBox(height: 24),
                  _buildNextEvent(context),
                  const SizedBox(height: 12),
                  bannerAdWidget(context), // ✅ Banner Ad
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    final screenH = MediaQuery.of(context).size.height;
    final logoSize = (screenH * 0.12).clamp(80.0, 120.0);
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Center(
        child:Text(
          AppLocalizations.of(context).appTitle,
          style: GoogleFonts.playfairDisplay(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color:Appcolor.prayerCardBg,
          ),
        ),
      ),
    );
  }

  Widget _buildNextEvent(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final now = DateTime.now();
    final todayHijri = settings.getHijriDate(now);
    
    // Find next event
    IslamicEvent? nextEvent;
    for (var e in islamicEvents) {
      if (e.month > todayHijri.month || (e.month == todayHijri.month && e.day >= todayHijri.day)) {
        nextEvent = e;
        break;
      }
    }
    nextEvent ??= islamicEvents.first;

    Color color;
    IconData icon;
    switch (nextEvent.type) {
      case 'eid': color = const Color(0xFF2E7D32); icon = Icons.celebration; break;
      case 'martyrdom': color = const Color(0xFFC62828); icon = Icons.water_drop; break;
      case 'birth': color = const Color(0xFFF9A825); icon = Icons.star; break;
      case 'fast': color = const Color(0xFF1565C0); icon = Icons.nightlight_round; break;
      default: color = const Color(0xFF4E342E); icon = Icons.event;
    }

    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const JafariCalendarScreen()),
      ),
      borderRadius: BorderRadius.circular(28),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
          border: Border.all(color: color.withOpacity(0.05)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size:25),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Row(
                    children: [
                      Text(
                        AppLocalizations.of(context).upcomingEvent,
                        style: GoogleFonts.lato(
                          fontSize: 8,
                          fontWeight: FontWeight.w900,
                          color: color.withOpacity(0.5),
                          letterSpacing: 1.2,
                        ),
                      ),
                      //const SizedBox(width: 8),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    nextEvent.title,
                    maxLines: 1,
                    overflow: TextOverflow.visible,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF3E2723),
                    ),
                  ),
                  Text(
                    '${nextEvent.day} ${HijriDate.monthNames[nextEvent.month - 1]}',
                    style: GoogleFonts.lato(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF8D6E63),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right, color: color.withOpacity(0.3), size: 20),
          ],
        ),
      ),
    );
  }
}