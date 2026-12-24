import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/i18n/l10n.dart';
import '../../../../core/utils/hijri_utils.dart';
import '../../../../first/ad_manager/banner_ui.dart';
import '../../../../first/rescoures/appcolor.dart';
import '../../../calendar/jafari_calendar_page.dart'
    show typeColor, typeIcon, visualType;
import '../controllers/home_controller.dart';
import '../../../../core/widgets/donate_card.dart';
import '../widgets/home_extra_cards.dart';
import '../widgets/prayer_carousel.dart';
import '../widgets/quick_access_grid.dart';

/// FIRST's Home screen look (v1.0.4 / v1.1.0) on Tawalla's architecture:
/// title, prayer / Hijri-date carousel, Quick Access grid, next occasion
/// and the banner ad. Below them, in the same tile style, the rest of the
/// app's sections ([MoreGrid]).
class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Appcolor.bg,
      body: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.15,
              child: Image.asset('assets/home_bg.png', fit: BoxFit.cover),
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
                  bannerAdWidget(context),
                  const SizedBox(height: 30),
                  const MoreGrid(),
                  const SizedBox(height: 30),
                  // v1.4.0 (from SECOND v1.7.0): continue reading, today's
                  // dua / ziyarat, ayah of the day and Donate, in FIRST's
                  // card style, below the existing sections (the banner
                  // keeps its place).
                  const ContinueReadingCard(),
                  const SizedBox(height: 16),
                  const RecommendedTodayCard(),
                  const DailyAyahCard(),
                  const DonateCard(),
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Center(
        child: Text(
          L10n.appName,
          textAlign: TextAlign.center,
          style: GoogleFonts.playfairDisplay(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Appcolor.prayerCardBg,
          ),
        ),
      ),
    );
  }

  Widget _buildNextEvent(BuildContext context) {
    return Obx(() {
      final next = controller.nextOccasion.value;
      if (next == null) return const SizedBox.shrink();
      final t = visualType(next.event.type);
      final color = t == 'special' ? const Color(0xFF4E342E) : typeColor(t);
      final icon = typeIcon(t);
      return InkWell(
        key: const Key('home-next-event'),
        onTap: controller.openCalendar,
        borderRadius: BorderRadius.circular(28),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.08),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
            border: Border.all(color: color.withValues(alpha: 0.05)),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 25),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'UPCOMING EVENT'.tr,
                          style: GoogleFonts.lato(
                            fontSize: 8,
                            fontWeight: FontWeight.w900,
                            color: color.withValues(alpha: 0.5),
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      next.event.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF3E2723),
                      ),
                    ),
                    Text(
                      '${next.event.day} ${HijriUtils.monthNames[next.event.month - 1].tr}',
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
              Icon(
                Icons.chevron_right,
                color: color.withValues(alpha: 0.3),
                size: 20,
              ),
            ],
          ),
        ),
      );
    });
  }
}
