import 'package:quran_app/utils/l10n_helpers.dart';
import 'package:quran_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:quran_app/models/hijri_date.dart';
import 'package:quran_app/models/prayer_time_model.dart';
import 'package:quran_app/providers/jafari_prayer_time_controller.dart';
import 'package:quran_app/rescoures/appcolor.dart';
import 'package:quran_app/screens/calander.dart';
import 'package:quran_app/screens/prayertime.dart';

import '../../models/islamic_event.dart';
import '../../providers/settings_provider.dart';

class PrayerCarousel extends StatefulWidget {
  const PrayerCarousel({super.key});

  @override
  State<PrayerCarousel> createState() => _PrayerCarouselState();
}

class _PrayerCarouselState extends State<PrayerCarousel> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PrayerTimesProvider>(
      builder: (context, controller, child) {
        final nextPrayer = controller.nextPrayer ??
            const PrayerTime(
              name: 'Next Prayer',
              arabicName: '-',
              time: '-',
              icon: Icons.timer,
              color: Colors.grey,
            );

        return Column(
          children: [
            Container(
              height: 190,
              margin: EdgeInsets.symmetric(horizontal: 24),
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) =>
                    setState(() => _currentPage = index),
                itemCount: 2,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _PrayerCard(prayer: nextPrayer);
                  } else {
                    return const _IslamicDateCard();
                  }
                },
              ),
            ),
            _buildPageIndicator(),
          ],
        );
      },
    );
  }

  Widget _buildPageIndicator() {
    return Padding(
      padding: EdgeInsets.only(top: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(2, (index) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: EdgeInsets.symmetric(horizontal: 4),
            height: 6,
            width: _currentPage == index ? 12 : 6,
            decoration: BoxDecoration(
              color: _currentPage == index
                  ? Appcolor.brown800
                  : Appcolor.brown400.withOpacity(0.3),
              borderRadius: BorderRadius.circular(3),
            ),
          );
        }),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Prayer Card
// ─────────────────────────────────────────────────────────────
class _PrayerCard extends StatelessWidget {
  final PrayerTime prayer;
  const _PrayerCard({required this.prayer});

  @override
  Widget build(BuildContext context) {
    final now        = DateTime.now();
    final dayName    = DateFormat('EEEE', Localizations.localeOf(context).toString()).format(now);
    final dayNum     = DateFormat('d').format(now);
    final monthShort = DateFormat('MMM', Localizations.localeOf(context).toString()).format(now);

    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PrayerTimesScreen()),
      ),
      borderRadius: BorderRadius.circular(24),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          return Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.center,
                colors: [
                  Color(0xFF5D4037),
                  Color(0xFF3E2723),
                  Color(0xFF3E2723),
                  Color(0xFF5D4037),
                  Color(0xFF5D4037),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).nextPrayer,
                  style: GoogleFonts.lato(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: (w * 0.08).clamp(16.0, 22.0),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    // ── Date box ──────────────────────────────────
                    Container(
                      width: (w * 0.25).clamp(60.0, 75.0),
                      height: (w * 0.3).clamp(70.0, 90.0),
                      decoration: BoxDecoration(
                        color: Appcolor.appbarbg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white.withOpacity(0.2)),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: Appcolor.brown800,
                              borderRadius: const BorderRadius.only(
                                topRight: Radius.circular(11),
                                topLeft:  Radius.circular(11),
                              ),
                            ),
                            height: 24,
                            width: double.infinity,
                            child: Center(
                              child: Text(
                                dayName,
                                maxLines: 1,
                                style: GoogleFonts.lato(
                                  color: Colors.white70,
                                  fontSize: 9,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  dayNum,
                                  style: GoogleFonts.lato(
                                    color: Appcolor.brown800,
                                    fontSize: (w * 0.1).clamp(24.0, 32.0),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '$monthShort $dayNum',
                                  style: GoogleFonts.lato(
                                    color: Appcolor.brown800,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    // ── Prayer name + time ─────────────────────────
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            prayer.name == 'Next Prayer' ? AppLocalizations.of(context).nextPrayer : prayerName(AppLocalizations.of(context), prayer.name),
                            style: GoogleFonts.lato(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: (w * 0.06).clamp(14.0, 18.0),
                            ),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              prayer.time,
                              style: GoogleFonts.lato(
                                color: Colors.white,
                                fontSize: (w * 0.12).clamp(24.0, 32.0),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                ),
                const SizedBox(height: 4),
              ],
            ),
          );
        }
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Islamic Date Card
// ─────────────────────────────────────────────────────────────
class _IslamicDateCard extends StatelessWidget {
  const _IslamicDateCard();
  
  List<IslamicEvent> eventsFor(int month, int day) {
    return islamicEvents
        .where((event) => event.month == month && event.day == day)
        .toList();
  }
  
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final prayerController = context.watch<PrayerTimesProvider>();
    final todayHijri = settings.getHijriDate(DateTime.now());
    final eventsToday = eventsFor(todayHijri.month, todayHijri.day);
    final now = DateTime.now();

    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const JafariCalendarScreen()),
      ),
      borderRadius: BorderRadius.circular(24),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          return Container(
            decoration: BoxDecoration(
              color: Appcolor.appbarbg,
              borderRadius: BorderRadius.circular(24),
              image: const DecorationImage(
                image: AssetImage('assets/home_bg.png'),
                opacity: 0.05,
                fit: BoxFit.cover,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                // ── Large Arabic Month Background ──
                Positioned(
                  right: -10,
                  bottom: -10,
                  child: Opacity(
                    opacity: 0.08,
                    child: Text(
                      todayHijri.monthNameAr,
                      style: GoogleFonts.amiri(
                        fontSize: 80,
                        fontWeight: FontWeight.bold,
                        color: Appcolor.brown800,
                      ),
                    ),
                  ),
                ),
                
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Header ──
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.of(context).today,
                                style: GoogleFonts.lato(
                                  color: Appcolor.brown800.withOpacity(0.6),
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              Row(
                                children: [
                                  Icon(Icons.location_on, size: 10, color: Appcolor.goldAccent),
                                  const SizedBox(width: 4),
                                  Text(
                                    prayerController.locationLabel,
                                    style: GoogleFonts.lato(
                                      color: Appcolor.brown800.withOpacity(0.8),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Appcolor.brown800.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.auto_awesome,
                              color: Appcolor.goldAccent,
                              size: 16,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      
                      // ── Central Date Display ──
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            todayHijri.day.toString(),
                            style: GoogleFonts.amiri(
                              color: Appcolor.brown800,
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              height: 1,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  todayHijri.monthName,
                                  style: GoogleFonts.amiri(
                                    color: Appcolor.brown800,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    height: 1,
                                  ),
                                ),
                                Text(
                                  '${todayHijri.year} AH',
                                  style: GoogleFonts.lato(
                                    color: Appcolor.brown800.withOpacity(0.5),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      
                      const Spacer(),
                      
                      // ── Footer (Gregorian & Events) ──
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            DateFormat('EEEE, d MMM yyyy', Localizations.localeOf(context).toString()).format(now),
                            style: GoogleFonts.lato(
                              color: Appcolor.brown800.withOpacity(0.6),
                              fontSize: 12,
                            ),
                          ),
                          if (eventsToday.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Appcolor.goldAccent.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.stars, color: Appcolor.brown800, size: 12),
                                  const SizedBox(width: 4),
                                  Text(
                                    AppLocalizations.of(context).specialDay,
                                    style: GoogleFonts.lato(
                                      color: Appcolor.brown800,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}