import 'package:get/get.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../../../core/widgets/mihrab_kit.dart';
import '../../domain/entities/mushaf_pages.dart';
import '../../domain/entities/surah_info.dart';

/// v1.5.0 (mushaf page): the surah's name in a gold cartouche, Meccan /
/// Medinan and the ayah count on one side, the mushaf page on the other,
/// then the Bismillah on the plain page (no pattern behind Quranic text).
class SurahHeader extends StatelessWidget {
  const SurahHeader({
    super.key,
    required this.info,
    required this.bismillah,
    required this.arabicFontSize,
  });

  final SurahInfo info;
  final String bismillah;
  final double arabicFontSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 70,
            child: CustomPaint(
              painter: _CartouchePainter(
                fill: Rd.tint(context),
                line: AppColors.accent,
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 48),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'سُورَةُ ${info.nameArabic}',
                      textDirection: TextDirection.rtl,
                      style: AppFonts.arabicStyle(
                        size: 30,
                        height: 1.5,
                        color: Rd.ink(context),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  Rd.caps(
                    '@type · @count ayahs'.trParams({
                      'type': info.revelationLabel,
                      'count': '${info.totalVerses}',
                    }),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Rd.eyebrow(context),
                ),
              ),
              Text(
                Rd.caps(
                  'Page @n'.trParams({
                    'n': '${MushafPages.pageOf(info.id, 1)}',
                  }),
                ),
                style: Rd.eyebrow(context),
              ),
            ],
          ),
          if (info.showsBismillahHeader && bismillah.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 14, bottom: 6),
              child: Text(
                bismillah,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,
                style: AppFonts.quranStyle(
                  size: arabicFontSize,
                  height: 2,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            )
          else
            const SizedBox(height: 8),
        ],
      ),
    );
  }
}

/// Elongated hexagonal cartouche with a double gold line.
class _CartouchePainter extends CustomPainter {
  _CartouchePainter({required this.fill, required this.line});
  final Color fill;
  final Color line;

  Path _shape(Size s, double inset) {
    final h = s.height, w = s.width;
    final tip = h * 0.62;
    return Path()
      ..moveTo(inset, h / 2)
      ..lineTo(tip, inset)
      ..lineTo(w - tip, inset)
      ..lineTo(w - inset, h / 2)
      ..lineTo(w - tip, h - inset)
      ..lineTo(tip, h - inset)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final outer = _shape(size, 1);
    canvas.drawPath(outer, Paint()..color = fill);
    canvas.drawPath(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = line,
    );
    canvas.drawPath(
      _shape(size, 7),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = line.withValues(alpha: 0.6),
    );
  }

  @override
  bool shouldRepaint(covariant _CartouchePainter old) =>
      old.fill != fill || old.line != line;
}
