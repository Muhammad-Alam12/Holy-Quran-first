import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../i18n/app_locales.dart';
import '../theme/app_colors.dart';

/// v1.5.0 "Mihrab & Manuscript" design kit: the shared colours (resolved
/// for the light / dark theme), type styles and building blocks of the
/// redesigned screens. Only AppColors values are used.
class Rd {
  Rd._();

  static bool isDark(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark;

  /// Right-to-left UI (Urdu, Arabic, Persian): headings use the theme's
  /// Naskh face instead of Playfair Display.
  static bool get rtlUi =>
      AppLocales.rtlCodes.contains(Get.locale?.languageCode ?? 'en');

  /// Latin-script UI: Playfair Display has the glyphs.
  static bool get latinUi => const {
    'en',
    'id',
    'tr',
    'fr',
    'es',
  }.contains(Get.locale?.languageCode ?? 'en');

  static Color bg(BuildContext c) =>
      isDark(c) ? AppColors.darkBackground : AppColors.background;
  static Color card(BuildContext c) =>
      isDark(c) ? AppColors.darkCard : AppColors.card;

  /// Tinted tile (sand / gold-soft parchment).
  static Color tint(BuildContext c) =>
      isDark(c) ? AppColors.darkSurfaceHigh : AppColors.goldSoft;
  static Color ink(BuildContext c) =>
      isDark(c) ? AppColors.lightText : AppColors.secondary;
  static Color muted(BuildContext c) =>
      isDark(c) ? AppColors.darkMutedText : AppColors.mutedText;
  static Color line(BuildContext c) =>
      isDark(c) ? AppColors.darkDivider : AppColors.divider;
  static Color eyebrowColor(BuildContext c) =>
      isDark(c) ? AppColors.accent : AppColors.goldDeep;

  /// Dark espresso tile (Holy Quran, selected surah, Famous duas).
  static const Color espresso = AppColors.secondary;

  /// Big serif heading (Playfair Display for Latin scripts).
  static TextStyle display(
    BuildContext c, {
    double size = 22,
    Color? color,
    FontWeight weight = FontWeight.w700,
    double? height,
  }) {
    final col = color ?? ink(c);
    if (latinUi) {
      return GoogleFonts.playfairDisplay(
        fontSize: size,
        fontWeight: weight,
        color: col,
        height: height,
      );
    }
    final base = Theme.of(c).textTheme.titleLarge ?? const TextStyle();
    return base.copyWith(
      fontSize: rtlUi ? size * 0.9 : size * 0.86,
      fontWeight: weight,
      color: col,
      height: height,
    );
  }

  /// Small uppercase gold label above a title.
  static TextStyle eyebrow(BuildContext c, {Color? color, double size = 10.5}) {
    final base = Theme.of(c).textTheme.labelSmall ?? const TextStyle();
    return base.copyWith(
      fontSize: rtlUi ? size + 1.5 : size,
      fontWeight: FontWeight.w900,
      letterSpacing: latinUi ? 1.5 : 0,
      color: color ?? eyebrowColor(c),
    );
  }

  static TextStyle title(BuildContext c, {double size = 15, Color? color}) =>
      (Theme.of(c).textTheme.titleMedium ?? const TextStyle()).copyWith(
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: color ?? ink(c),
      );

  static TextStyle body(BuildContext c, {double size = 12.5, Color? color}) =>
      (Theme.of(c).textTheme.bodySmall ?? const TextStyle()).copyWith(
        fontSize: size,
        color: color ?? muted(c),
      );

  /// Upper-cased eyebrow text (only changes Latin text).
  static String caps(String s) => latinUi ? s.toUpperCase() : s;

  /// Bottom space a scrolling page leaves for the floating dock (the
  /// shell adds the dock to the bottom padding it hands its pages).
  static double scrollBottom(BuildContext c) =>
      MediaQuery.paddingOf(c).bottom + 16;
}

/// A pointed mihrab arch (straight sides, two curves meeting at a point).
Path mihrabPath(Size s, {double shoulder = 0.5, double inset = 0}) {
  final w = s.width - inset * 2;
  final h = s.height - inset * 2;
  final l = inset, r = inset + w, top = inset, mid = inset + w / 2;
  final bottom = s.height - inset;
  // The curves rise over at most 1.1 widths so a tall frame keeps a
  // pointed arch instead of a long spire.
  final rise = math.min(h * shoulder, w * 0.55);
  final sh = top + rise;
  return Path()
    ..moveTo(l, bottom)
    ..lineTo(l, sh)
    ..quadraticBezierTo(l, top + rise * 0.3, mid, top)
    ..quadraticBezierTo(r, top + rise * 0.3, r, sh)
    ..lineTo(r, bottom)
    ..close();
}

class MihrabClipper extends CustomClipper<Path> {
  const MihrabClipper({this.shoulder = 0.5});
  final double shoulder;
  @override
  Path getClip(Size size) => mihrabPath(size, shoulder: shoulder);
  @override
  bool shouldReclip(covariant MihrabClipper old) => old.shoulder != shoulder;
}

/// Outlined arch (one or two gold lines), used for frames and badges.
class MihrabOutlinePainter extends CustomPainter {
  MihrabOutlinePainter({
    required this.color,
    this.fill,
    this.shoulder = 0.5,
    this.stroke = 1.4,
    this.inner = 0,
  });
  final Color color;
  final Color? fill;
  final double shoulder;
  final double stroke;

  /// Distance of a second, thinner inner line (0 = none).
  final double inner;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = mihrabPath(size, shoulder: shoulder, inset: stroke / 2);
    if (fill != null) canvas.drawPath(outer, Paint()..color = fill!);
    canvas.drawPath(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = color,
    );
    if (inner > 0) {
      canvas.drawPath(
        mihrabPath(size, shoulder: shoulder, inset: inner),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke * 0.6
          ..color = color.withValues(alpha: 0.6),
      );
    }
  }

  @override
  bool shouldRepaint(covariant MihrabOutlinePainter old) =>
      old.color != color || old.fill != fill || old.shoulder != shoulder;
}

/// Number in a small arch (surah numbers, card badges).
class ArchBadge extends StatelessWidget {
  const ArchBadge(this.text, {super.key, this.onDark = false, this.size = 28});
  final String text;
  final bool onDark;
  final double size;

  @override
  Widget build(BuildContext context) {
    final gold = onDark ? AppColors.accent : AppColors.accent;
    return SizedBox(
      width: size,
      height: size * 1.2,
      child: CustomPaint(
        painter: MihrabOutlinePainter(
          color: gold,
          fill: onDark ? Colors.transparent : Rd.tint(context),
          shoulder: 0.45,
          stroke: 1.2,
        ),
        child: Padding(
          padding: EdgeInsets.only(top: size * 0.32),
          child: Center(
            child: FittedBox(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: onDark ? AppColors.goldLight : Rd.ink(context),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Rounded card of the redesign: card colour, hairline border, soft shadow.
class RdCard extends StatelessWidget {
  const RdCard({
    super.key,
    required this.child,
    this.onTap,
    this.color,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
    this.borderColor,
    this.dashed = false,
    this.semanticLabel,
  });
  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? borderColor;
  final bool dashed;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    final content = Padding(padding: padding, child: child);
    final box = Material(
      color: color ?? Rd.card(context),
      borderRadius: r,
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: r,
          border: Border.all(
            color: borderColor ?? Rd.line(context),
            width: dashed ? 1.2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: (Rd.isDark(context) ? Colors.black : AppColors.secondary)
                  .withValues(alpha: Rd.isDark(context) ? 0.25 : 0.05),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: box,
      ),
    );
  }
}

/// 42 dp round icon button (search, notifications, filters).
class RdRoundButton extends StatelessWidget {
  const RdRoundButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Rd.card(context),
        shape: CircleBorder(side: BorderSide(color: Rd.line(context))),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(icon, size: 21, color: Rd.ink(context)),
          ),
        ),
      ),
    );
  }
}

/// Page title block of the tab screens: serif title, gold Arabic line
/// under it, round actions on the end; a back arrow when the page was
/// pushed on its own (outside the dock).
class RdPageHeader extends StatelessWidget {
  const RdPageHeader({
    super.key,
    required this.title,
    this.arabic,
    this.subtitle,
    this.actions = const [],
    this.trailing,
    this.compact = false,
  });
  final String title;
  final String? arabic;

  /// A shorter header (smaller title, the Arabic beside it) for screens
  /// that must fit on one phone screen, such as the tasbih.
  final bool compact;
  final String? subtitle;
  final List<Widget> actions;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final canPop = ModalRoute.of(context)?.canPop ?? false;
    if (compact) return _compact(context, canPop);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(canPop ? 8 : 20, 10, 20, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (canPop) BackButton(color: Rd.ink(context)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Rd.display(context, size: 30, height: 1.1),
                ),
                if (arabic != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 40),
                    child: Text(
                      arabic!,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 22,
                        height: 1.35,
                        color: AppColors.goldDeep,
                        locale: Locale('ar'),
                      ),
                    ),
                  ),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(subtitle!, style: Rd.body(context, size: 12)),
                  ),
              ],
            ),
          ),
          for (final a in actions) ...[const SizedBox(width: 8), a],
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }

  Widget _compact(BuildContext context, bool canPop) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(canPop ? 4 : 16, 4, 16, 2),
      child: Row(
        children: [
          if (canPop) BackButton(color: Rd.ink(context)),
          // One line: the title, then the Arabic in gold in whatever room
          // is left (faded when short), so a narrow screen or large text
          // never overflows.
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => Row(
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: box.maxWidth),
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Rd.display(context, size: 22, height: 1.1),
                    ),
                  ),
                  if (arabic != null)
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: 6,
                          top: 4,
                        ),
                        child: Text(
                          arabic!,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.fade,
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 17,
                            height: 1.2,
                            color: AppColors.goldDeep,
                            locale: Locale('ar'),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          for (final a in actions) ...[const SizedBox(width: 6), a],
          if (trailing != null) ...[const SizedBox(width: 6), trailing!],
        ],
      ),
    );
  }
}

/// Section heading: serif title and an optional gold action link.
class RdSectionHeader extends StatelessWidget {
  const RdSectionHeader(
    this.title, {
    super.key,
    this.action,
    this.onAction,
    this.padding = const EdgeInsets.fromLTRB(20, 24, 20, 12),
    this.actionKey,
  });
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Rd.display(context, size: 21),
            ),
          ),
          if (action != null)
            InkWell(
              key: actionKey,
              onTap: onAction,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: Text(
                  action!,
                  style: Rd.title(
                    context,
                    size: 12.5,
                    color: Rd.eyebrowColor(context),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Pill chip (Duas filters, reader language toggles).
class RdChip extends StatelessWidget {
  const RdChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.dense = false,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final dark = Rd.isDark(context);
    final fg = selected
        ? (dark ? AppColors.midnight : AppColors.goldLight)
        : Rd.ink(context);
    return Material(
      color: selected
          ? (dark ? AppColors.darkPrimary : AppColors.secondary)
          : Colors.transparent,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected
              ? Colors.transparent
              : AppColors.accent.withValues(alpha: 0.55),
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: dense ? 12 : 16,
            vertical: dense ? 6 : 9,
          ),
          child: Text(
            label,
            style: Rd.title(context, size: dense ? 12 : 13, color: fg),
          ),
        ),
      ),
    );
  }
}

/// Gold hairlines with a centre diamond.
class RdOrnament extends StatelessWidget {
  const RdOrnament({super.key, this.width = 220});
  final double width;

  @override
  Widget build(BuildContext context) {
    Widget rule(bool flip) => Expanded(
      child: Container(
        height: 1,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: flip
                ? [AppColors.accent, AppColors.accent.withValues(alpha: 0)]
                : [AppColors.accent.withValues(alpha: 0), AppColors.accent],
          ),
        ),
      ),
    );
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        child: Row(
          children: [
            rule(false),
            const SizedBox(width: 8),
            Transform.rotate(
              angle: 0.785398,
              child: Container(width: 7, height: 7, color: AppColors.accent),
            ),
            const SizedBox(width: 8),
            rule(true),
          ],
        ),
      ),
    );
  }
}

/// Small square icon well used on bento tiles.
class RdIconWell extends StatelessWidget {
  const RdIconWell(this.icon, {super.key, this.onDark = false, this.size = 40});
  final IconData icon;
  final bool onDark;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: onDark ? AppColors.mocha.withValues(alpha: 0.9) : Rd.tint(context),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Icon(
      icon,
      size: size * 0.52,
      color: onDark ? AppColors.accent : AppColors.goldDeep,
    ),
  );
}

/// The dark floating pill toolbar of the readers (play, progress, tools).
class RdFloatingToolbar extends StatelessWidget {
  const RdFloatingToolbar({
    super.key,
    required this.playIcon,
    required this.playTooltip,
    required this.onPlay,
    required this.label,
    required this.actions,
  });
  final IconData playIcon;
  final String playTooltip;
  final VoidCallback onPlay;
  final String label;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.midnight,
      elevation: 10,
      shadowColor: Colors.black54,
      shape: const StadiumBorder(),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Tooltip(
              message: playTooltip,
              child: Material(
                color: AppColors.accent,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onPlay,
                  child: SizedBox(
                    width: 42,
                    height: 42,
                    child: Icon(playIcon, color: AppColors.midnight),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            // Flexible: the label gives way first on narrow phones.
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 110),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.goldLight,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 1,
              height: 22,
              color: AppColors.goldLight.withValues(alpha: 0.25),
            ),
            ...actions,
          ],
        ),
      ),
    );
  }
}

/// An icon button for [RdFloatingToolbar].
class RdToolbarButton extends StatelessWidget {
  const RdToolbarButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    visualDensity: VisualDensity.compact,
    color: AppColors.goldLight,
    disabledColor: AppColors.goldLight.withValues(alpha: 0.35),
    iconSize: 21,
    onPressed: onPressed,
    icon: Icon(icon),
  );
}

/// v1.5.1: the one app bar of every pushed screen that has no header of
/// its own (prayer times, A'mal, Masumeen, library, bookmarks, alarms, AI
/// chat, search, legal pages, typography): parchment background, serif
/// title, ink icons and a gold hairline under it. Takes the same
/// arguments as the [AppBar] it wraps.
class RdAppBar extends StatelessWidget implements PreferredSizeWidget {
  const RdAppBar({
    super.key,
    this.title,
    this.actions,
    this.leading,
    this.bottom,
    this.automaticallyImplyLeading = true,
    this.centerTitle = false,
    this.backgroundColor,
    this.titleSpacing,
  });

  final Widget? title;
  final double? titleSpacing;
  final List<Widget>? actions;
  final Widget? leading;
  final PreferredSizeWidget? bottom;
  final bool automaticallyImplyLeading;
  final bool centerTitle;
  final Color? backgroundColor;

  static const double _height = 60;

  @override
  Size get preferredSize =>
      Size.fromHeight(_height + (bottom?.preferredSize.height ?? 0) + 1);

  @override
  Widget build(BuildContext context) {
    final ink = Rd.ink(context);
    final bar = AppBar(
      title: title,
      actions: actions,
      leading: leading,
      bottom: bottom,
      automaticallyImplyLeading: automaticallyImplyLeading,
      centerTitle: centerTitle,
      toolbarHeight: _height,
      titleSpacing:
          leading == null && !(ModalRoute.of(context)?.canPop ?? false)
          ? 20
          : 2,
      backgroundColor: backgroundColor ?? Rd.bg(context),
      surfaceTintColor: Colors.transparent,
      foregroundColor: ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      iconTheme: IconThemeData(color: ink, size: 24),
      actionsIconTheme: IconThemeData(color: ink, size: 23),
      actionsPadding: const EdgeInsetsDirectional.only(end: 6),
      titleTextStyle: Rd.display(context, size: 21, height: 1.2),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: bar),
        // Gold hairline fading out at both ends.
        Container(
          height: 1,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.accent.withValues(alpha: 0),
                AppColors.accent.withValues(alpha: 0.55),
                AppColors.accent.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
