import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constants/quran_languages.dart';
import '../../../../core/i18n/l10n.dart';
import '../../../../core/services/settings_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../../../core/utils/hijri_utils.dart';
import '../../../../core/utils/prayer_calc.dart';
import '../../../../core/widgets/donate_card.dart';
import '../../../../core/widgets/mihrab_kit.dart';
import '../../../amal/amal_data.dart';
import '../../../calendar/jafari_calendar_page.dart' show typeColor, visualType;
import '../../../duas/data/dua_models.dart';
import '../../../duas/presentation/controllers/duas_controller.dart';
import '../../../legal/legal_links.dart';
import '../../../legal/legal_pages.dart';
import '../../../quran/domain/entities/ayah.dart';
import '../../../quran/domain/entities/surah_info.dart';
import '../../../quran/domain/repositories/quran_repository.dart';
import '../../../quran/presentation/controllers/quran_controller.dart';
import '../../../shell/main_shell.dart';
import '../../daily_recommendation.dart';
import '../controllers/home_controller.dart';
import 'home_extra_cards.dart' show DailyAyahCard;

String _locale() => Get.locale?.toLanguageTag() ?? 'en';

/// "Thursday" in the UI language (English names as fallback).
String weekdayName(DateTime d) {
  try {
    return DateFormat.EEEE(_locale()).format(d);
  } catch (_) {
    return DateFormat.EEEE('en').format(d);
  }
}

/// "24 December 2026" in the UI language.
String gregorianLong(DateTime d) {
  try {
    return DateFormat.yMMMMd(_locale()).format(d);
  } catch (_) {
    return HijriUtils.formatGregorian(d);
  }
}

/// "Sunday, 3 January 2027" in the UI language.
String gregorianFull(DateTime d) {
  try {
    return DateFormat.yMMMMEEEEd(_locale()).format(d);
  } catch (_) {
    return HijriUtils.formatGregorian(d);
  }
}

// ------------------------------------------------------------ For today --

/// Horizontal carousel: today's dua, today's ziyarat and the ayah of the
/// day (and today's occasions, when there are any).
class ForTodaySection extends GetView<HomeController> {
  const ForTodaySection({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<DuasController>()) return const SizedBox.shrink();
    final duas = Get.find<DuasController>();
    return Obx(() {
      if (duas.isLoading.value) return const SizedBox.shrink();
      final now = controller.today.value;
      final rec = DailyRecommendation.forDay(now, duas.all);
      final day = weekdayName(now);
      final events = controller.todayEvents.toList();
      final cards = <Widget>[
        for (final e in events)
          _TodayCard(
            eyebrow: Rd.caps('Today'.tr),
            arabic: null,
            title: e.title,
            subtitle: HijriUtils.formatEnglish(controller.hijri.value),
            accent: typeColor(visualType(e.type)),
            onTap: controller.openCalendar,
          ),
        if (rec.dua != null)
          _TodayCard(
            key: const Key('home-recommended-today'),
            eyebrow: Rd.caps('Today · @day'.trParams({'day': day})),
            arabic: rec.dua!.nameArabic,
            title: rec.dua!.title,
            subtitle: '@n lines'.trParams({'n': '${rec.dua!.lines}'}),
            tinted: true,
            onTap: () => Get.toNamed(
              AppRoutes.duaReader,
              arguments: {'id': rec.dua!.id},
            ),
          ),
        if (rec.ziyarat != null)
          _TodayCard(
            eyebrow: Rd.caps('Ziyarat of the day'.tr),
            arabic: rec.ziyarat!.nameArabic,
            arabicColor: AppColors.mourning,
            title: rec.ziyarat!.title,
            subtitle: '@n lines'.trParams({'n': '${rec.ziyarat!.lines}'}),
            onTap: () => Get.toNamed(
              AppRoutes.duaReader,
              arguments: {'id': rec.ziyarat!.id},
            ),
          ),
        const _AyahOfTheDayCard(),
      ];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RdSectionHeader(
            'For today'.tr,
            action: 'All duas'.tr,
            onAction: () => controller.openTab(ShellTab.duas, AppRoutes.duas),
          ),
          SizedBox(
            // Grows with the system text size so large text never clips
            // the cards (320 dp wide phones at 130 %).
            height: 182 + (MediaQuery.textScalerOf(context).scale(10) / 10 - 1)
                .clamp(0.0, 1.0) * 100,
            child: ListView.separated(
              key: const Key('home-for-today'),
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              itemCount: cards.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, i) => cards[i],
            ),
          ),
        ],
      );
    });
  }
}

double _carouselWidth(BuildContext c) =>
    math.min(MediaQuery.sizeOf(c).width * 0.62, 300);

class _TodayCard extends StatelessWidget {
  const _TodayCard({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.arabic,
    this.arabicColor,
    this.tinted = false,
    this.accent,
  });
  final String eyebrow;
  final String? arabic;
  final Color? arabicColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool tinted;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _carouselWidth(context),
      child: RdCard(
        onTap: onTap,
        color: tinted ? Rd.tint(context) : null,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              eyebrow,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Rd.eyebrow(context, color: accent),
            ),
            const Spacer(),
            if (arabic != null && arabic!.isNotEmpty)
              Text(
                arabic!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                textDirection: TextDirection.rtl,
                style: AppFonts.arabicStyle(
                  size: 28,
                  height: 1.5,
                  color: arabicColor ?? Rd.ink(context),
                ),
              ),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Rd.title(context, size: 15),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Rd.body(context),
            ),
          ],
        ),
      ),
    );
  }
}

/// The ayah of the day (same pick as before: one per date for everyone).
class _AyahOfTheDayCard extends StatefulWidget {
  const _AyahOfTheDayCard();

  @override
  State<_AyahOfTheDayCard> createState() => _AyahOfTheDayCardState();
}

class _AyahOfTheDayCardState extends State<_AyahOfTheDayCard> {
  Future<(SurahInfo, Ayah)?>? _future;
  String? _key;

  Future<(SurahInfo, Ayah)?> _load(String lang) async {
    try {
      final repo = Get.find<QuranRepository>();
      final total = await repo.totalAyahCount();
      if (total == 0) return null;
      var remaining = DailyAyahCard.ordinalFor(DateTime.now(), total);
      final surahs = await repo.getSurahList(lang: lang);
      for (final s in surahs) {
        if (remaining <= s.totalVerses) {
          final a = await repo.getAyah(s.id, remaining, lang: lang);
          return a == null ? null : (s, a);
        }
        remaining -= s.totalVerses;
      }
    } catch (_) {}
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<QuranRepository>()) return const SizedBox.shrink();
    final s = Get.find<SettingsService>();
    return Obx(() {
      final lang = s.translationLang.value;
      final now = DateTime.now();
      final key = '$lang ${now.year}-${now.month}-${now.day}';
      if (key != _key) {
        _key = key;
        _future = _load(lang);
      }
      return FutureBuilder<(SurahInfo, Ayah)?>(
        future: _future,
        builder: (context, snap) {
          final data = snap.data;
          if (data == null) return const SizedBox.shrink();
          final (surah, ayah) = data;
          final l = QuranLanguages.byCode(lang);
          return SizedBox(
            width: _carouselWidth(context),
            child: RdCard(
              key: const Key('home-daily-ayah'),
              color: Rd.isDark(context)
                  ? AppColors.darkSurfaceHigh
                  : AppColors.parchment,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              onTap: () => Get.toNamed(
                AppRoutes.surahReader,
                arguments: {'surahId': ayah.surahId, 'ayahId': ayah.number},
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    Rd.caps('Ayah of the day'.tr),
                    style: Rd.eyebrow(context),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: Text(
                      ayah.arabic,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: AppFonts.quranStyle(
                        size: 19,
                        height: 1.8,
                        color: Rd.ink(context),
                      ),
                    ),
                  ),
                  if (ayah.translation != null)
                    Text(
                      ayah.translation!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textDirection: l.isRtl
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      style: Rd.body(context),
                    ),
                  Text(
                    '${surah.displayName} ${ayah.key}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Rd.title(context, size: 14),
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }
}

// ------------------------------------------------------------ next event --

/// The next occasion as a tear-off calendar page.
class NextEventCard extends GetView<HomeController> {
  const NextEventCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final next = controller.nextOccasion.value;
      final date = controller.nextOccasionDate;
      if (next == null || date == null) return const SizedBox.shrink();
      final t = visualType(next.event.type);
      final color = t == 'special' ? AppColors.primary : typeColor(t);
      final days = next.daysLeft;
      final when = days == 0
          ? 'Today'.tr
          : days == 1
          ? 'Tomorrow'.tr
          : 'in @n days'.trParams({'n': '$days'});
      return Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
        child: InkWell(
          key: const Key('home-next-event'),
          onTap: controller.openCalendar,
          borderRadius: BorderRadius.circular(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CalendarPage(
                month: HijriUtils.monthNames[next.event.month - 1].tr,
                day: '${next.event.day}',
                year: '${next.hijriYear}',
                color: AppColors.mourning,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: Rd.line(context))),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        Rd.caps('Next event · @when'.trParams({'when': when})),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Rd.eyebrow(
                          context,
                          color: color == AppColors.primary
                              ? AppColors.mourning
                              : color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        next.event.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Rd.display(context, size: 17),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        gregorianFull(date),
                        style: Rd.body(context, size: 13),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _CalendarPage extends StatelessWidget {
  const _CalendarPage({
    required this.month,
    required this.day,
    required this.year,
    required this.color,
  });
  final String month;
  final String day;
  final String year;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      decoration: BoxDecoration(
        color: Rd.card(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Rd.line(context)),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondary.withValues(alpha: 0.10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: color,
            padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 4),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                Rd.caps(month),
                style: const TextStyle(
                  color: AppColors.goldLight,
                  fontWeight: FontWeight.w900,
                  fontSize: 11,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
          Text(day, style: Rd.display(context, size: 28, height: 1.25)),
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(year, style: Rd.body(context, size: 10.5)),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- bento --

/// Explore: Holy Quran, Tasbih, Qibla, Islamic calendar, this month's
/// a'mal and the 14 Masumeen.
class ExploreBento extends GetView<HomeController> {
  const ExploreBento({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        children: [
          SizedBox(
            height: 228,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _QuranTile(controller)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _TasbihTile(controller)),
                      const SizedBox(height: 12),
                      Expanded(child: _QiblaTile(controller)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          RdCard(
            key: const Key('tile-${AppRoutes.calendar}'),
            color: Rd.tint(context),
            onTap: controller.openCalendar,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/images/calnder.png',
                    width: 52,
                    height: 52,
                    errorBuilder: (_, _, _) => const RdIconWell(
                      Icons.calendar_month_rounded,
                      size: 52,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Islamic calendar'.tr,
                        style: Rd.title(context, size: 16),
                      ),
                      Text(
                        'Events, A\'maal by month and Hijri dates'.tr,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Rd.body(context),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded,
                  color: Rd.ink(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 118,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Obx(() {
                    final m = controller.hijri.value.hMonth;
                    return _WordTile(
                      key: const Key('tile-${AppRoutes.amalMonth}'),
                      eyebrow: 'Month'.tr,
                      arabic: HijriUtils.arabicMonths[m - 1],
                      title: 'A\'maal of @month'.trParams({
                        'month': HijriUtils.monthNames[m - 1].tr,
                      }),
                      subtitle: controller.amalThisMonth.value > 0
                          ? '@n deeds & duas'.trParams({
                              'n': '${controller.amalThisMonth.value}',
                            })
                          : 'Mafatih al-Jinan'.tr,
                      onTap: () {
                        controller.open(AppRoutes.amalMonth);
                      },
                    );
                  }),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _WordTile(
                    key: const Key('tile-${AppRoutes.masumeen}'),
                    eyebrow: 'Learn'.tr,
                    arabic: '١٤',
                    title: '14 Masumeen'.tr,
                    subtitle: 'Lives & ziyarat'.tr,
                    onTap: () => controller.open(AppRoutes.masumeen),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuranTile extends StatelessWidget {
  const _QuranTile(this.c);
  final HomeController c;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: const Key('tile-${AppRoutes.surahList}'),
      color: Rd.isDark(context) ? AppColors.darkSurfaceHigh : Rd.espresso,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => c.openTab(ShellTab.quran, AppRoutes.surahList),
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.accent.withValues(alpha: 0.45),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.topCenter,
                      child: Text(
                        'القرآن الكريم',
                        textDirection: TextDirection.rtl,
                        style: AppFonts.arabicStyle(
                          size: 40,
                          height: 1.4,
                          color: AppColors.goldLight,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    'Holy Quran'.tr,
                    style: Rd.display(context, size: 20, color: Colors.white),
                  ),
                  Text(
                    '114 surahs · 30 juz'.tr,
                    style: Rd.body(context, color: AppColors.sand),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TasbihTile extends StatelessWidget {
  const _TasbihTile(this.c);
  final HomeController c;

  @override
  Widget build(BuildContext context) {
    return RdCard(
      key: const Key('tile-${AppRoutes.tasbeeh}'),
      onTap: () => c.open(AppRoutes.tasbeeh),
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      child: Obx(() {
        final n = c.tasbihToday.value;
        return Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Tasbih'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Rd.title(context, size: 14.5),
                  ),
                  Text(
                    '@n today'.trParams({'n': '$n'}),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Rd.body(context, size: 12),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 46,
              height: 46,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: (n % 100) / 100,
                    strokeWidth: 4,
                    color: AppColors.accent,
                    backgroundColor: Rd.line(context),
                  ),
                  FittedBox(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text('$n', style: Rd.title(context, size: 13)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _QiblaTile extends StatelessWidget {
  const _QiblaTile(this.c);
  final HomeController c;

  static String _point(double deg) {
    const pts = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    final p = pts[((deg % 360) / 45).round() % 8];
    return p.split('').map((l) => 'compass.$l'.tr).join();
  }

  @override
  Widget build(BuildContext context) {
    return RdCard(
      key: const Key('tile-${AppRoutes.qibla}'),
      onTap: () => c.openTab(ShellTab.qibla, AppRoutes.qibla),
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      child: Obx(() {
        final lat = c.location.lat.value, lng = c.location.lng.value;
        final bearing = (lat == null || lng == null)
            ? null
            : PrayerCalc.qiblaBearing(lat, lng);
        return Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(Rd.caps('Qibla'.tr), style: Rd.eyebrow(context)),
                  const Spacer(),
                  Text(
                    bearing == null
                        ? 'Set location'.tr
                        : '${bearing.round()}° ${_point(bearing)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Rd.title(context, size: 15),
                  ),
                  if (bearing != null)
                    Text(
                      'from @place'.trParams({'place': c.locationLabel}),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Rd.body(context, size: 11.5),
                    ),
                ],
              ),
            ),
            SizedBox(
              width: 46,
              height: 46,
              child: CustomPaint(
                painter: _MiniCompass(bearing ?? 0, face: Rd.tint(context)),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _MiniCompass extends CustomPainter {
  _MiniCompass(this.bearing, {required this.face});
  final double bearing;
  final Color face;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    canvas.drawCircle(c, r, Paint()..color = face);
    canvas.drawCircle(
      c,
      r - 1,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = AppColors.accent,
    );
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(bearing * math.pi / 180);
    final needle = Path()
      ..moveTo(0, -r + 6)
      ..lineTo(4, 0)
      ..lineTo(-4, 0)
      ..close();
    canvas.drawPath(needle, Paint()..color = AppColors.mourning);
    final tail = Path()
      ..moveTo(0, r - 6)
      ..lineTo(4, 0)
      ..lineTo(-4, 0)
      ..close();
    canvas.drawPath(tail, Paint()..color = AppColors.sand);
    canvas.restore();
    canvas.drawCircle(c, 2.5, Paint()..color = AppColors.secondary);
  }

  @override
  bool shouldRepaint(covariant _MiniCompass old) =>
      old.bearing != bearing || old.face != face;
}

class _WordTile extends StatelessWidget {
  const _WordTile({
    super.key,
    required this.eyebrow,
    required this.arabic,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final String eyebrow;
  final String arabic;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return RdCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  Rd.caps(eyebrow),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Rd.eyebrow(context),
                ),
              ),
              Text(
                arabic,
                textDirection: TextDirection.rtl,
                style: AppFonts.arabicStyle(
                  size: 24,
                  height: 1.2,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Rd.title(context, size: 14.5),
          ),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Rd.body(context, size: 12),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------- continue reading --

/// Pick up where you left: the last read ayah with a bookmark ribbon,
/// its Arabic and the progress through the Quran.
class ContinueReadingTile extends StatelessWidget {
  const ContinueReadingTile({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<QuranController>()) return const SizedBox.shrink();
    final c = Get.find<QuranController>();
    final home = Get.find<HomeController>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Obx(() {
        final pos = c.lastRead.value;
        final surah = pos == null ? null : c.surahById(pos.surahId);
        final progress = c.quranProgress.value;
        return RdCard(
          key: const Key('home-continue-reading'),
          padding: EdgeInsets.zero,
          onTap: () => pos == null
              ? home.openTab(ShellTab.quran, AppRoutes.surahList)
              : Get.toNamed(
                  AppRoutes.surahReader,
                  arguments: {'surahId': pos.surahId, 'ayahId': pos.ayahId},
                ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 18),
                child: CustomPaint(
                  size: const Size(30, 48),
                  painter: _RibbonPainter(),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 18, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Rd.caps(
                          pos == null
                              ? 'Start reading'.tr
                              : 'Continue reading'.tr,
                        ),
                        style: Rd.eyebrow(context),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        surah == null
                            ? 'Open the Holy Quran'.tr
                            : '@surah · Ayah @n'.trParams({
                                'surah': surah.displayName,
                                'n': '${pos!.ayahId}',
                              }),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Rd.display(context, size: 19),
                      ),
                      if (surah != null)
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: Text(
                            surah.nameArabic,
                            textDirection: TextDirection.rtl,
                            style: AppFonts.arabicStyle(
                              size: 24,
                              height: 1.6,
                              color: Rd.ink(context),
                            ),
                          ),
                        ),
                      if (pos != null) ...[
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 5,
                            color: AppColors.accent,
                            backgroundColor: Rd.line(context),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '@p% of the Quran'.trParams({
                            'p': (progress * 100).toStringAsFixed(1),
                          }),
                          style: Rd.body(context, size: 12),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _RibbonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width / 2, size.height - 10)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(p, Paint()..color = AppColors.accent);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------- index --

class _IndexItem {
  const _IndexItem(
    this.icon,
    this.title,
    this.subtitle,
    this.onTap, {
    this.key,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? key;
}

/// Two-column list of the most used sections.
class HomeIndex extends GetView<HomeController> {
  const HomeIndex({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final bookmarks = Get.isRegistered<QuranController>()
          ? Get.find<QuranController>().bookmarkKeys.length
          : 0;
      final saved = Get.isRegistered<DuasController>()
          ? Get.find<DuasController>().favourites.length
          : 0;
      final items = [
        _IndexItem(
          Icons.local_library_rounded,
          'Library'.tr,
          'Books & sermons'.tr,
          () => controller.open(AppRoutes.library),
          key: AppRoutes.library,
        ),
        _IndexItem(
          Icons.bookmark_rounded,
          'Bookmarks'.tr,
          '@n saved'.trParams({'n': '$bookmarks'}),
          () => controller.open(AppRoutes.quranBookmarks),
          key: AppRoutes.quranBookmarks,
        ),
        _IndexItem(
          Icons.auto_awesome_rounded,
          'AI guide'.tr,
          'Ask about any text'.tr,
          () => controller.open(AppRoutes.aiChat),
          key: AppRoutes.aiChat,
        ),
        _IndexItem(
          Icons.alarm_rounded,
          'Prayer alarms'.tr,
          'Adhan and reminders'.tr,
          () => controller.open(AppRoutes.alarms),
          key: AppRoutes.alarms,
        ),
        _IndexItem(
          Icons.access_time_filled_rounded,
          'Prayer times'.tr,
          'Full month table'.tr,
          () => controller.open(AppRoutes.prayerTimes),
          key: AppRoutes.prayerTimes,
        ),
        _IndexItem(
          Icons.star_rounded,
          'Saved duas'.tr,
          '@n duas'.trParams({'n': '$saved'}),
          () => controller.open(
            AppRoutes.duaList,
            arguments: {'favourites': true},
          ),
          key: 'saved-duas',
        ),
      ];
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Wrap(
          spacing: 14,
          children: [
            for (final it in items)
              LayoutBuilder(
                builder: (context, _) {
                  final w = (MediaQuery.sizeOf(context).width - 36 - 14) / 2;
                  return SizedBox(width: w, child: _IndexRow(it));
                },
              ),
          ],
        ),
      );
    });
  }
}

class _IndexRow extends StatelessWidget {
  const _IndexRow(this.it);
  final _IndexItem it;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: it.key == null ? null : Key('index-${it.key}'),
      onTap: it.onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Rd.line(context))),
        ),
        child: Row(
          children: [
            Icon(it.icon, size: 22, color: AppColors.goldDeep),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    it.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Rd.title(context, size: 14.5),
                  ),
                  Text(
                    it.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Rd.body(context, size: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Every section of the app in one sheet (Home → Index → See all).
class AllSectionsSheet extends StatelessWidget {
  const AllSectionsSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Rd.bg(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const AllSectionsSheet(),
  );

  @override
  Widget build(BuildContext context) {
    final home = Get.find<HomeController>();
    void go(String route, {Object? args}) {
      Get.back<void>();
      home.open(route, arguments: args);
    }

    void tab(ShellTab t, String route) {
      Get.back<void>();
      home.openTab(t, route);
    }

    final groups = <(String, List<_IndexItem>)>[
      (
        'Read'.tr,
        [
          _IndexItem(
            Icons.menu_book_rounded,
            'Holy Quran'.tr,
            '114 surahs · 30 juz'.tr,
            () => tab(ShellTab.quran, AppRoutes.surahList),
          ),
          _IndexItem(
            Icons.volunteer_activism_rounded,
            'Duas & Ziyarat'.tr,
            'Mafatih al-Jinan'.tr,
            () => tab(ShellTab.duas, AppRoutes.duas),
          ),
          _IndexItem(
            Icons.search_rounded,
            'Search'.tr,
            'Quran, duas and library'.tr,
            () => go(AppRoutes.search),
          ),
          _IndexItem(
            Icons.bookmark_rounded,
            'Bookmarks'.tr,
            'Quran'.tr,
            () => go(AppRoutes.quranBookmarks),
          ),
          _IndexItem(
            Icons.star_rounded,
            'Saved duas'.tr,
            'Duas & Ziyarat'.tr,
            () => go(AppRoutes.duaList, args: {'favourites': true}),
          ),
        ],
      ),
      (
        'Worship'.tr,
        [
          _IndexItem(
            Icons.access_time_filled_rounded,
            'Prayer times'.tr,
            'Full month table'.tr,
            () => go(AppRoutes.prayerTimes),
          ),
          _IndexItem(
            Icons.alarm_rounded,
            'Prayer alarms'.tr,
            'Adhan and reminders'.tr,
            () => go(AppRoutes.alarms),
          ),
          _IndexItem(
            Icons.explore_rounded,
            'Qibla'.tr,
            'Compass'.tr,
            () => tab(ShellTab.qibla, AppRoutes.qibla),
          ),
          _IndexItem(
            Icons.blur_circular_rounded,
            'Tasbih'.tr,
            'Tasbih of Zahra (s)'.tr,
            () => go(AppRoutes.tasbeeh),
          ),
          _IndexItem(
            Icons.calendar_month_rounded,
            'Islamic calendar'.tr,
            'Events and Hijri dates'.tr,
            () => go(AppRoutes.calendar),
          ),
          _IndexItem(
            Icons.nightlight_round,
            'A\'mal of the months'.tr,
            'All 12 months (Mafatih al-Jinan)'.tr,
            () => go(AppRoutes.amal),
          ),
        ],
      ),
      (
        'Learn'.tr,
        [
          _IndexItem(
            Icons.auto_awesome_rounded,
            '14 Masumeen'.tr,
            'Lives & ziyarat'.tr,
            () => go(AppRoutes.masumeen),
          ),
          _IndexItem(
            Icons.star_border_rounded,
            'By Masoom'.tr,
            'Duas & ziyarat of the 14 Masumeen'.tr,
            () => go(AppRoutes.byMasum),
          ),
          _IndexItem(
            Icons.local_library_rounded,
            'Library'.tr,
            'Books & sermons'.tr,
            () => go(AppRoutes.library),
          ),
          _IndexItem(
            Icons.auto_awesome_rounded,
            'AI guide'.tr,
            'Ask about any text'.tr,
            () => go(AppRoutes.aiChat),
          ),
        ],
      ),
      (
        'App'.tr,
        [
          _IndexItem(
            Icons.settings_rounded,
            'Settings'.tr,
            'Language, fonts, prayer times'.tr,
            () => tab(ShellTab.more, AppRoutes.settings),
          ),
          _IndexItem(Icons.info_outline_rounded, 'About'.tr, L10n.appName, () {
            Get.back<void>();
            Get.to<void>(() => const AboutPage());
          }),
          _IndexItem(
            Icons.privacy_tip_outlined,
            'Privacy Policy'.tr,
            'Opens in your browser'.tr,
            () {
              Get.back<void>();
              LegalLinks.open(LegalLink.privacy);
            },
          ),
          _IndexItem(
            Icons.gavel_rounded,
            'Terms and Conditions'.tr,
            'Opens in your browser'.tr,
            () {
              Get.back<void>();
              LegalLinks.open(LegalLink.terms);
            },
          ),
          _IndexItem(
            Icons.favorite_rounded,
            'Donate now'.tr,
            'Write to the developer to support the app'.tr,
            () {
              Get.back<void>();
              Donate.writeEmail();
            },
          ),
        ],
      ),
    ];
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        key: const Key('all-sections'),
        controller: scroll,
        padding: EdgeInsets.fromLTRB(
          0,
          12,
          0,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Rd.line(context),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          RdSectionHeader(
            'All sections'.tr,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
          ),
          for (final (title, items) in groups) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Text(Rd.caps(title), style: Rd.eyebrow(context)),
            ),
            for (final it in items)
              ListTile(
                leading: Icon(it.icon, color: AppColors.goldDeep),
                title: Text(it.title, style: Rd.title(context, size: 15)),
                subtitle: Text(it.subtitle, style: Rd.body(context)),
                onTap: it.onTap,
              ),
          ],
        ],
      ),
    );
  }
}

// -------------------------------------------------------------- support --

class SupportCard extends StatelessWidget {
  const SupportCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: RdCard(
        key: const Key('home-support'),
        borderColor: AppColors.accent.withValues(alpha: 0.6),
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        onTap: Donate.writeEmail,
        child: Row(
          children: [
            const Icon(
              Icons.favorite_rounded,
              color: AppColors.mourning,
              size: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Support the app'.tr,
                    style: Rd.title(context, size: 15),
                  ),
                  Text(
                    'Free for everyone. If it benefits you, help keep it running.'
                        .tr,
                    style: Rd.body(context, size: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: Donate.writeEmail,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: AppColors.goldLight,
              ),
              child: Text('Donate'.tr),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kept for callers that list a dua quickly.
String duaLines(DuaInfo d) => '@n lines'.trParams({'n': '${d.lines}'});

/// Hijri month a'mal count (for tests).
Future<int> amalCount(int month) async {
  final months = await AmalRepository.load();
  return months.firstWhereOrNull((m) => m.month == month)?.entries.length ?? 0;
}
