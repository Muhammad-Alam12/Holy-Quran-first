import 'package:quran_app/l10n/app_localizations.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quran_app/rescoures/appcolor.dart';
import 'package:quran_app/screens/calander.dart';
import 'package:quran_app/screens/qibla.dart';
import 'package:quran_app/screens/quran_tabs_screen.dart';
import 'package:quran_app/screens/settings_screen.dart';
import 'package:quran_app/screens/tasbi.dart';
import 'package:quran_app/screens/dua_screen.dart';

class QuickAccessGrid extends StatelessWidget {
  const QuickAccessGrid({super.key});

  void _showComingSoonDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Appcolor.brown800,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Appcolor.appbarbg.withOpacity(0.4),
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.hourglass_top_rounded, color: Appcolor.appbarbg, size: 48),
              const SizedBox(height: 20),
              Text(
                AppLocalizations.of(context).comingSoon,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                AppLocalizations.of(context).comingSoonBody,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.white70),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Appcolor.appbarbg,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(AppLocalizations.of(context).ok),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).quickAccess,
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
              _ModernMenuCard(
                title: AppLocalizations.of(context).navQuran,
                icon: 'assets/home/quran.png',
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QuranTabsScreen())),
              ),
              _ModernMenuCard(
                title: AppLocalizations.of(context).navDua,
                icon: 'assets/home/dua.png',
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DuaScreen())),
              ),
              _ModernMenuCard(
                title: AppLocalizations.of(context).navTasbih,
                icon: 'assets/home/tasbi.png',
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TasbiScreen())),
              ),
              _ModernMenuCard(
                title: AppLocalizations.of(context).navQibla,
                icon: 'assets/images/qibla.webp',
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QiblaScreen())),
              ),
              _ModernMenuCard(
                title: AppLocalizations.of(context).navCalendar,
                icon: 'assets/images/calnder.png',
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const JafariCalendarScreen())),
              ),
              _ModernMenuCard(
                title: AppLocalizations.of(context).navSettings,
                iconData: Icons.settings,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ModernMenuCard extends StatelessWidget {
  final String title;
  final String? icon;
  final IconData? iconData;
  final VoidCallback onTap;

  const _ModernMenuCard({
    required this.title,
    this.icon,
    this.iconData,
    required this.onTap,
  });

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
                  color: Appcolor.brown800.withOpacity(0.03),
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
                  Icon(
                    iconData,
                    size: size * 0.4,
                    color: Appcolor.brown800,
                  ),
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
        }
      ),
    );
  }
}

