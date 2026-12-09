import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../first/rescoures/appcolor.dart';
import '../controllers/home_controller.dart';

/// FIRST's Quick Access grid (same six tiles, artwork and order). Each tile
/// opens the Tawalla screen for that feature; Calendar opens FIRST's
/// calendar look.
class QuickAccessGrid extends GetView<HomeController> {
  const QuickAccessGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return _TileSection(
      title: 'Quick Access'.tr,
      tiles: [
        _Tile('Quran', icon: 'assets/home/quran.png', route: AppRoutes.surahList),
        _Tile('Dua', icon: 'assets/home/dua.png', route: AppRoutes.duas),
        _Tile('Tasbih', icon: 'assets/home/tasbi.png', route: AppRoutes.tasbeeh),
        _Tile('Qibla', icon: 'assets/images/qibla.webp', route: AppRoutes.qibla),
        _Tile(
          'Calendar',
          icon: 'assets/images/calnder.png',
          route: AppRoutes.calendar,
        ),
        _Tile('Settings', iconData: Icons.settings, route: AppRoutes.settings),
      ],
      onOpen: controller.open,
    );
  }
}

/// v1.2.0: the rest of Tawalla's sections, appended under FIRST's Home
/// content in FIRST's own tile style (nothing above it moves).
class MoreGrid extends GetView<HomeController> {
  const MoreGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return _TileSection(
      title: 'More'.tr,
      tiles: const [
        _Tile(
          'Prayer Times',
          iconData: Icons.access_time_filled_rounded,
          route: AppRoutes.prayerTimes,
        ),
        _Tile(
          "A'maal by month",
          iconData: Icons.event_note_rounded,
          route: AppRoutes.amal,
        ),
        _Tile(
          '14 Masumeen',
          iconData: Icons.auto_stories_rounded,
          route: AppRoutes.masumeen,
        ),
        _Tile(
          'Library',
          iconData: Icons.local_library_rounded,
          route: AppRoutes.library,
        ),
        _Tile(
          'Bookmarks',
          iconData: Icons.bookmark_rounded,
          route: AppRoutes.quranBookmarks,
        ),
        _Tile('Search', iconData: Icons.search_rounded, route: AppRoutes.search),
        _Tile(
          'AI guide',
          iconData: Icons.auto_awesome_rounded,
          route: AppRoutes.aiChat,
        ),
        _Tile(
          'My alarms',
          iconData: Icons.alarm_rounded,
          route: AppRoutes.alarms,
        ),
        _Tile(
          'Saved',
          iconData: Icons.star_rounded,
          route: AppRoutes.librarySaved,
        ),
      ],
      onOpen: controller.open,
    );
  }
}

class _Tile {
  const _Tile(this.titleKey, {this.icon, this.iconData, required this.route});
  final String titleKey;
  final String? icon;
  final IconData? iconData;
  final String route;
}

class _TileSection extends StatelessWidget {
  const _TileSection({
    required this.title,
    required this.tiles,
    required this.onOpen,
  });

  final String title;
  final List<_Tile> tiles;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.playfairDisplay(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Appcolor.brown800,
            ),
          ),
          const SizedBox(height: 24),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 0.9,
            children: [
              for (final t in tiles)
                _ModernMenuCard(
                  key: Key('tile-${t.route}'),
                  title: t.titleKey.tr,
                  icon: t.icon,
                  iconData: t.iconData,
                  onTap: () => onOpen(t.route),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ModernMenuCard extends StatelessWidget {
  const _ModernMenuCard({
    super.key,
    required this.title,
    this.icon,
    this.iconData,
    required this.onTap,
  });

  final String title;
  final String? icon;
  final IconData? iconData;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.maxWidth;
          return Container(
            decoration: BoxDecoration(
              color: Appcolor.appbarbg,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Appcolor.brown800.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null)
                  Image.asset(
                    icon!,
                    height: size * 0.55,
                    width: size * 0.55,
                    fit: BoxFit.contain,
                  )
                else if (iconData != null)
                  Icon(iconData, size: size * 0.4, color: Appcolor.brown800),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.lato(
                      fontSize: size * 0.14,
                      fontWeight: FontWeight.w800,
                      color: Appcolor.brown800,
                    ),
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
