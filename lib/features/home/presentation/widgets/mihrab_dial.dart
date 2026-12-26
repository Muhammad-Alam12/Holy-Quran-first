import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/i18n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/mihrab_kit.dart';
import '../controllers/home_controller.dart';

/// Points drawn on the sun-path dial, in time order.
const dialPrayers = ['Fajr', 'Sunrise', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];

/// Position (0 = Fajr, 1 = Isha) of [t] on the dial, or null outside it.
double? dialFraction(Map<String, DateTime?> times, DateTime t) {
  final a = times['Fajr'], b = times['Isha'];
  if (a == null || b == null || !b.isAfter(a)) return null;
  final f = t.difference(a).inSeconds / b.difference(a).inSeconds;
  return f < 0 || f > 1 ? null : f;
}

/// "1h 42m" / "12m" until [at].
String countdownLabel(Duration d) {
  if (d.isNegative) return '';
  final h = d.inHours, m = d.inMinutes % 60;
  final s = h > 0
      ? 'duration.hm'.trParams({'h': '$h', 'm': '$m'})
      : 'duration.m'.trParams({'m': '${math.max(1, m)}'});
  return 'in @time'.trParams({'time': s});
}

/// v1.5.0 Home hero: the mihrab arch with the next prayer and the sun-path
/// dial of today's times (PrayerService, the user's method and place).
class MihrabPrayerCard extends GetView<HomeController> {
  const MihrabPrayerCard({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Rd.isDark(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Semantics(
        button: true,
        child: GestureDetector(
          key: const Key('home-prayer-card'),
          behavior: HitTestBehavior.opaque,
          onTap: () => controller.open(AppRoutes.prayerTimes),
          child: CustomPaint(
            painter: _MihrabFramePainter(dark: dark),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 54, 20, 18),
              child: Obx(() {
                final p = controller.prayer;
                final next = p.next.value;
                final now = p.now.value;
                final times = Map<String, DateTime?>.from(p.today);
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      Rd.caps('Next prayer'.tr),
                      style: Rd.eyebrow(context, size: 11),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        controller.nextPrayerName,
                        key: const Key('home-next-prayer'),
                        style: Rd.display(context, size: 44, height: 1.15),
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (next != null)
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 10,
                        runSpacing: 4,
                        children: [
                          Text(
                            L10n.time(next.at),
                            style: Rd.title(context, size: 19),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Rd.tint(context),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.accent.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Text(
                              countdownLabel(next.at.difference(now)),
                              style: Rd.title(
                                context,
                                size: 13,
                                color: Rd.eyebrowColor(context),
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: FilledButton.tonalIcon(
                          onPressed: () =>
                              controller.open(AppRoutes.prayerTimes),
                          icon: const Icon(Icons.my_location_rounded, size: 18),
                          label: Text('Set location'.tr),
                        ),
                      ),
                    const SizedBox(height: 8),
                    if (times.isNotEmpty)
                      SunPathDial(times: times, now: now, next: next?.name),
                    const SizedBox(height: 6),
                    Container(height: 1, color: Rd.line(context)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 16,
                          color: AppColors.goldDeep,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '@place · @method'.trParams({
                              'place': controller.locationLabel,
                              'method': p.method.name.tr,
                            }),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Rd.body(context, size: 12.5),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _MihrabFramePainter extends CustomPainter {
  _MihrabFramePainter({required this.dark});
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = mihrabPath(size, shoulder: 0.3);
    final rect = Offset.zero & size;
    canvas.drawPath(
      outer,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? [AppColors.darkCard, AppColors.darkSurfaceHigh]
              : [AppColors.card, AppColors.goldSoft],
        ).createShader(rect),
    );
    canvas.drawPath(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = dark ? AppColors.darkDivider : AppColors.divider,
    );
    // Two gold lines inside the arch.
    canvas.drawPath(
      mihrabPath(size, shoulder: 0.3, inset: 10),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = AppColors.accent,
    );
    canvas.drawPath(
      mihrabPath(size, shoulder: 0.3, inset: 15),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..color = AppColors.accent.withValues(alpha: 0.55),
    );
    // Gold keystone diamond at the apex.
    final c = Offset(size.width / 2, 18);
    final d = Path()
      ..moveTo(c.dx, c.dy - 8)
      ..lineTo(c.dx + 8, c.dy)
      ..lineTo(c.dx, c.dy + 8)
      ..lineTo(c.dx - 8, c.dy)
      ..close();
    canvas.drawPath(d, Paint()..color = AppColors.accent);
  }

  @override
  bool shouldRepaint(covariant _MihrabFramePainter old) => old.dark != dark;
}

/// The day's prayers on the sun's path (Fajr on the start, Isha on the
/// end, Dhuhr at the top). The part of the day already passed is solid
/// gold; the next prayer has a ring.
class SunPathDial extends StatelessWidget {
  const SunPathDial({
    super.key,
    required this.times,
    required this.now,
    this.next,
  });
  final Map<String, DateTime?> times;
  final DateTime now;
  final String? next;

  @override
  Widget build(BuildContext context) {
    final points = <(String, DateTime, double)>[];
    for (final k in dialPrayers) {
      final t = times[k];
      if (t == null) continue;
      final f = dialFraction(times, t);
      if (f != null) points.add((k, t, f));
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        const h = 170.0;
        final geo = _DialGeometry(Size(w, h), rtl: rtl);
        final labelStyle = Rd.eyebrow(
          context,
          size: 10,
          color: Rd.muted(context),
        );
        final timeStyle = Rd.title(context, size: 14);
        return SizedBox(
          width: w,
          height: h,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _DialPainter(
                    geo: geo,
                    points: [for (final p in points) (p.$1, p.$3)],
                    nowFraction: dialFraction(times, now),
                    next: next,
                    track: Rd.line(context),
                  ),
                ),
              ),
              for (final (name, t, f) in points)
                _label(geo, name, t, f, labelStyle, timeStyle),
            ],
          ),
        );
      },
    );
  }

  Widget _label(
    _DialGeometry g,
    String name,
    DateTime t,
    double f,
    TextStyle ls,
    TextStyle ts,
  ) {
    // Fajr and Isha sit low at the ends: their labels go inside the arc;
    // the others outside (above / beside) it.
    final inside = name == 'Fajr' || name == 'Isha';
    final p = g.point(f);
    final n = g.normal(f); // outward
    final dir = inside ? -1.0 : 1.0;
    const lw = 64.0, lh = 34.0;
    final dist = inside ? 30.0 : 26.0;
    var cx = p.dx + n.dx * dist * dir;
    var cy = p.dy + n.dy * dist * dir;
    if (name == 'Sunrise' || name == 'Maghrib') cy -= 4;
    cx = cx.clamp(lw / 2 - 14, g.size.width - lw / 2 + 14);
    cy = cy.clamp(lh / 2, g.size.height - lh / 2);
    final isNext = name == next;
    return Positioned(
      left: cx - lw / 2,
      top: cy - lh / 2,
      width: lw,
      height: lh,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              Rd.caps(name.tr),
              style: isNext ? ls.copyWith(color: AppColors.goldDeep) : ls,
            ),
            Text(
              L10n.time(t).replaceAll(RegExp(r'\s?(AM|PM)$'), ''),
              style: ts,
            ),
          ],
        ),
      ),
    );
  }
}

class _DialGeometry {
  _DialGeometry(this.size, {required this.rtl});
  final Size size;
  final bool rtl;

  double get rx => size.width / 2 - 34;
  double get ry => size.height - 58;
  Offset get center => Offset(size.width / 2, size.height - 22);

  /// Angle for a fraction of the day (start of the line = Fajr).
  double angle(double f) {
    const a0 = math.pi * 0.96, a1 = math.pi * 0.04;
    final a = a0 + (a1 - a0) * f;
    return rtl ? math.pi - a : a;
  }

  Offset point(double f) {
    final a = angle(f);
    return Offset(center.dx + rx * math.cos(a), center.dy - ry * math.sin(a));
  }

  Offset normal(double f) {
    final a = angle(f);
    final v = Offset(math.cos(a) / rx, -math.sin(a) / ry);
    return v / v.distance;
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.geo,
    required this.points,
    required this.nowFraction,
    required this.next,
    required this.track,
  });
  final _DialGeometry geo;
  final List<(String, double)> points;
  final double? nowFraction;
  final String? next;
  final Color track;

  Path _arc(double from, double to) {
    final p = Path();
    const steps = 64;
    for (var i = 0; i <= steps; i++) {
      final o = geo.point(from + (to - from) * i / steps);
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Horizon.
    final hy = geo.center.dy + 4;
    canvas.drawLine(
      Offset(geo.center.dx - geo.rx, hy),
      Offset(geo.center.dx + geo.rx, hy),
      Paint()
        ..color = track
        ..strokeWidth = 1,
    );
    final done = nowFraction ?? 0;
    canvas.drawPath(
      _arc(0, 1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AppColors.accent.withValues(alpha: 0.28),
    );
    if (done > 0) {
      canvas.drawPath(
        _arc(0, done),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round
          ..color = AppColors.accent,
      );
    }
    for (final (name, f) in points) {
      final o = geo.point(f);
      final passed = nowFraction != null && f <= nowFraction!;
      if (name == next) {
        canvas.drawCircle(
          o,
          10,
          Paint()..color = AppColors.accent.withValues(alpha: 0.18),
        );
        canvas.drawCircle(
          o,
          7,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = AppColors.goldDeep,
        );
      } else {
        canvas.drawCircle(
          o,
          passed ? 6 : 5,
          Paint()
            ..color = passed
                ? AppColors.accent
                : AppColors.accent.withValues(alpha: 0.35),
        );
      }
    }
    // The sun now.
    if (nowFraction != null) {
      final o = geo.point(nowFraction!);
      canvas.drawCircle(
        o,
        11,
        Paint()..color = AppColors.accent.withValues(alpha: 0.22),
      );
      canvas.drawCircle(o, 6.5, Paint()..color = AppColors.accent);
      canvas.drawCircle(
        o,
        6.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = Colors.white.withValues(alpha: 0.9),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DialPainter old) =>
      old.nowFraction != nowFraction ||
      old.next != next ||
      old.points.length != points.length ||
      old.geo.size != geo.size ||
      old.track != track;
}
