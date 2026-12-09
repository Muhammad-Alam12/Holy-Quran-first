import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../app/routes/app_routes.dart';
import '../../../../core/utils/hijri_utils.dart';
import '../../../../first/rescoures/appcolor.dart';
import '../controllers/home_controller.dart';
import '../../../../core/theme/app_fonts.dart';

/// FIRST's two-card carousel: next prayer, and today's Islamic date.
/// Data: Tawalla's PrayerService / LocationService / CalendarService via
/// [HomeController].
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
    // FIRST's 190 px cards; they only grow when the system text size is
    // larger than normal, or for the taller Urdu/Arabic/Persian fonts, so
    // nothing overflows.
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final height = 190 * (textScale < 1 ? 1.0 : textScale) + (rtl ? 16 : 0);
    return Column(
      children: [
        Container(
          height: height,
          margin: const EdgeInsets.symmetric(horizontal: 24),
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemCount: 2,
            itemBuilder: (context, index) =>
                index == 0 ? const _PrayerCard() : const _IslamicDateCard(),
          ),
        ),
        _buildPageIndicator(),
      ],
    );
  }

  Widget _buildPageIndicator() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(2, (index) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            height: 6,
            width: _currentPage == index ? 12 : 6,
            decoration: BoxDecoration(
              color: _currentPage == index
                  ? Appcolor.brown800
                  : Appcolor.brown400.withValues(alpha: 0.3),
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
class _PrayerCard extends GetView<HomeController> {
  const _PrayerCard();

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    return Obx(() {
      final now = controller.today.value;
      final name = controller.nextPrayerName;
      final time = controller.nextPrayerTime;
      final dayName = DateFormat('EEEE', locale).format(now);
      final dayNum = DateFormat('d', locale).format(now);
      final monthShort = DateFormat('MMM', locale).format(now);
      return InkWell(
        key: const Key('home-prayer-card'),
        onTap: () => controller.open(AppRoutes.prayerTimes),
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
                    color: Colors.black.withValues(alpha: 0.2),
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
                    'Next Prayer'.tr,
                    style: GoogleFonts.lato(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: (w * 0.08).clamp(16.0, 22.0),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Container(
                        width: (w * 0.25).clamp(60.0, 75.0),
                        height: (w * 0.3).clamp(70.0, 90.0),
                        decoration: BoxDecoration(
                          color: Appcolor.appbarbg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              decoration: const BoxDecoration(
                                color: Appcolor.brown800,
                                borderRadius: BorderRadius.only(
                                  topRight: Radius.circular(11),
                                  topLeft: Radius.circular(11),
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
                              // Scales down only when large system text
                              // would not fit the fixed-height date card.
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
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
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              name,
                              style: GoogleFonts.lato(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: (w * 0.06).clamp(14.0, 18.0),
                              ),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                time,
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
          },
        ),
      );
    });
  }
}

// ─────────────────────────────────────────────────────────────
//  Islamic Date Card
// ─────────────────────────────────────────────────────────────
class _IslamicDateCard extends GetView<HomeController> {
  const _IslamicDateCard();

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    return Obx(() {
      final h = controller.hijri.value;
      final now = controller.today.value;
      final special = controller.todayEvents.isNotEmpty;
      final place = controller.locationLabel;
      return InkWell(
        key: const Key('home-date-card'),
        onTap: controller.openCalendar,
        borderRadius: BorderRadius.circular(24),
        child: Container(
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
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: -10,
                bottom: -10,
                child: Opacity(
                  opacity: 0.08,
                  child: Text(
                    HijriUtils.arabicMonths[h.hMonth - 1],
                    style: AppFonts.amiri(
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Today'.tr,
                                style: GoogleFonts.lato(
                                  color: Appcolor.brown800.withValues(
                                    alpha: 0.6,
                                  ),
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on,
                                    size: 10,
                                    color: Appcolor.goldAccent,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      place,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.lato(
                                        color: Appcolor.brown800.withValues(
                                          alpha: 0.8,
                                        ),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Appcolor.brown800.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.auto_awesome,
                            color: Appcolor.goldAccent,
                            size: 16,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${h.hDay}',
                          style: AppFonts.amiri(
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
                                HijriUtils.monthNames[h.hMonth - 1].tr,
                                style: AppFonts.amiri(
                                  color: Appcolor.brown800,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  height: 1,
                                ),
                              ),
                              Text(
                                '@year AH'.trParams({'year': '${h.hYear}'}),
                                style: GoogleFonts.lato(
                                  color: Appcolor.brown800.withValues(
                                    alpha: 0.5,
                                  ),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            DateFormat('EEEE, d MMM yyyy', locale).format(now),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.lato(
                              color: Appcolor.brown800.withValues(alpha: 0.6),
                              fontSize: 12,
                            ),
                          ),
                        ),
                        if (special)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Appcolor.goldAccent.withValues(
                                alpha: 0.15,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.stars,
                                  color: Appcolor.brown800,
                                  size: 12,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Special Day'.tr,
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
        ),
      );
    });
  }
}
