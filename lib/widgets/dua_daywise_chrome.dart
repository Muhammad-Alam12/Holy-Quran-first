import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/settings_provider.dart';
import '../rescoures/appcolor.dart';

/// Sliver hub header matching [DaywiseDuaScreen] — brown gradient, hero icon,
/// subtitle + optional description lines, Urdu-aware expanded title.
///
/// Uses [Navigator.pop] for the leading icon.
Widget buildDuaDaywiseHubSliverAppBar({
  required BuildContext context,
  required bool isUrdu,
  required SettingsProvider settings,
  required String titleText,
  String? subtitleText,
  String? descriptionText,
  IconData heroIcon = Icons.menu_book_rounded,
  /// Placed before the language chip (toolbar right), e.g. favourite.
  List<Widget> additionalActions = const [],
}) {
  final topPad = MediaQuery.of(context).padding.top;
  final collapsedBreakpoint = kToolbarHeight + topPad;

  return SliverAppBar(
    expandedHeight: 200,
    pinned: true,
    stretch: true,
    backgroundColor: Appcolor.brown800,
    leading: IconButton(
      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
      onPressed: () => Navigator.pop(context),
    ),
    actions: [
      ...additionalActions,
      GestureDetector(
        onTap: () => settings.setLanguage(isUrdu ? 'en' : 'ur'),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white30),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.translate, color: Colors.white, size: 16),
              const SizedBox(width: 4),
              Text(
                isUrdu ? 'EN' : 'اردو',
                style: GoogleFonts.lato(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    ],
    flexibleSpace: FlexibleSpaceBar(
      centerTitle: true,
      titlePadding: EdgeInsets.zero,
      title: LayoutBuilder(
        builder: (ctx, constraints) {
          final isCollapsed = constraints.maxHeight <= collapsedBreakpoint;
          if (!isCollapsed) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              titleText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: GoogleFonts.lato(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          );
        },
      ),
      background: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Appcolor.brown800, Color(0xFF1B0000)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
            ),
          ),
          Center(
            child: Opacity(
              opacity: 0.06,
              child: Icon(heroIcon, size: 160, color: Appcolor.goldAccent),
            ),
          ),
          Positioned(
            bottom: 40,
            left: 20,
            right: 20,
            child: Column(
              children: [
                Icon(heroIcon, color: Appcolor.goldAccent, size: 28),
                const SizedBox(height: 8),
                Text(
                  titleText,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
                  style: isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 15,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          height: 2.0,
                        )
                      : GoogleFonts.playfairDisplay(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                ),
                if (subtitleText != null && subtitleText.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitleText,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.lato(color: Colors.white54, fontSize: 11),
                  ),
                ],
                if (descriptionText != null && descriptionText.trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      descriptionText,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
                      style: GoogleFonts.lato(
                        color: Colors.white38,
                        fontSize: 10,
                        height: 1.35,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            bottom: -1,
            left: 0,
            right: 0,
            height: 36,
            child: Container(
              decoration: const BoxDecoration(
                color: Appcolor.bg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
