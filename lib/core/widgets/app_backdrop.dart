import 'package:flutter/material.dart';

import '../../first/ad_manager/adaptive_banner.dart';
import '../theme/app_colors.dart';
import 'islamic_pattern.dart';

/// v1.3.0 (v4 UI): the Home screen's backdrop for every browse screen: the
/// cream parchment wash with FIRST's faint arabesque (assets/home_bg.png)
/// in the light theme, a faint gold 8-point-star lattice in the dark one.
///
/// With [banner] an adaptive banner ad is placed BELOW the content, inside
/// the bottom safe area, so it never covers content or the system bar.
/// Never use it behind Quran / dua reading text with a banner.
class AppBackdrop extends StatelessWidget {
  const AppBackdrop({super.key, required this.child, this.banner = false});

  final Widget child;
  final bool banner;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final content = banner
        ? Column(
            children: [
              Expanded(child: child),
              const SafeArea(top: false, child: AdaptiveBanner()),
            ],
          )
        : child;
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: dark
                ? CustomPaint(
                    painter: IslamicPatternPainter(
                      color: AppColors.accent.withValues(alpha: 0.05),
                    ),
                  )
                : DecoratedBox(
                    decoration: const BoxDecoration(
                      gradient: AppColors.pageWash,
                    ),
                    child: Opacity(
                      opacity: 0.15,
                      child: Image.asset(
                        'assets/home_bg.png',
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
          ),
        ),
        content,
      ],
    );
  }
}
