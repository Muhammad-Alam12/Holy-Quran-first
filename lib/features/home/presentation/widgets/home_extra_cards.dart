import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constants/quran_languages.dart';
import '../../../../core/services/settings_service.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../../../first/rescoures/appcolor.dart';
import '../../../duas/data/dua_models.dart';
import '../../../duas/presentation/controllers/duas_controller.dart';
import '../../../quran/domain/entities/ayah.dart';
import '../../../quran/domain/entities/surah_info.dart';
import '../../../quran/domain/repositories/quran_repository.dart';
import '../../../quran/presentation/controllers/quran_controller.dart';
import '../../daily_recommendation.dart';

/// v1.4.0: the Home extras ported from SECOND v1.7.0 (continue reading,
/// ayah of the day, recommended today), drawn in FIRST's Home look: white
/// rounded cards like the "Upcoming event" card, brown Playfair titles,
/// Lato text and the gold accent.
class FirstHomeCard extends StatelessWidget {
  const FirstHomeCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(28),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: Appcolor.brown800.withValues(alpha: 0.05),
              ),
              boxShadow: [
                BoxShadow(
                  color: Appcolor.brown800.withValues(alpha: 0.06),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Small capital label used on FIRST's Home cards ("UPCOMING EVENT").
class FirstCardLabel extends StatelessWidget {
  const FirstCardLabel(this.text, {super.key, this.icon});
  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 16, color: Appcolor.goldAccent),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            text.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.lato(
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
              color: Appcolor.brown400,
            ),
          ),
        ),
      ],
    );
  }
}

TextStyle _title() => GoogleFonts.playfairDisplay(
  fontSize: 15,
  fontWeight: FontWeight.bold,
  color: const Color(0xFF3E2723),
);

TextStyle _body() => GoogleFonts.lato(
  fontSize: 13,
  fontWeight: FontWeight.w600,
  color: Appcolor.brown400,
);

/// Continue reading the Quran from the last read ayah, with progress.
class ContinueReadingCard extends StatelessWidget {
  const ContinueReadingCard({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<QuranController>()) return const SizedBox.shrink();
    final c = Get.find<QuranController>();
    return Obx(() {
      final pos = c.lastRead.value;
      final surah = pos == null ? null : c.surahById(pos.surahId);
      final progress = c.quranProgress.value;
      return FirstHomeCard(
        key: const Key('home-continue-reading'),
        onTap: () => pos == null
            ? Get.toNamed(AppRoutes.surahList)
            : Get.toNamed(
                AppRoutes.surahReader,
                arguments: {'surahId': pos.surahId, 'ayahId': pos.ayahId},
              ),
        child: Row(
          children: [
            const Icon(
              Icons.menu_book_rounded,
              color: Appcolor.brown800,
              size: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FirstCardLabel(
                    pos == null ? 'Start reading'.tr : 'Continue reading'.tr,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    surah == null
                        ? 'Open the Holy Quran'.tr
                        : '@surah • Ayah @n'.trParams({
                            'surah': surah.displayName,
                            'n': '${pos!.ayahId}',
                          }),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _title(),
                  ),
                  if (pos != null) ...[
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 5,
                        color: Appcolor.goldAccent,
                        backgroundColor: Appcolor.quickAccessBg,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '@p% of the Quran'.trParams({
                        'p': (progress * 100).toStringAsFixed(1),
                      }),
                      style: _body().copyWith(fontSize: 11),
                    ),
                  ],
                ],
              ),
            ),
            if (surah != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8),
                child: Text(
                  surah.nameArabic,
                  textDirection: TextDirection.rtl,
                  style: AppFonts.arabicStyle(
                    size: 22,
                    height: 1.5,
                    color: Appcolor.brown800,
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }
}

/// One ayah per calendar day (the same for everyone on that date), in the
/// reader's translation.
class DailyAyahCard extends StatefulWidget {
  const DailyAyahCard({super.key});

  /// 1-based ordinal of the day's ayah among [total] ayat.
  static int ordinalFor(DateTime day, int total) {
    final dayNumber =
        DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
    return (dayNumber * 7919) % total + 1; // prime stride
  }

  @override
  State<DailyAyahCard> createState() => _DailyAyahCardState();
}

class _DailyAyahCardState extends State<DailyAyahCard> {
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
    if (!Get.isRegistered<QuranRepository>() ||
        !Get.isRegistered<SettingsService>()) {
      return const SizedBox.shrink();
    }
    final settings = Get.find<SettingsService>();
    return Obx(() {
      final langCode = settings.translationLang.value;
      final now = DateTime.now();
      final key = '$langCode ${now.year}-${now.month}-${now.day}';
      if (key != _key) {
        _key = key;
        _future = _load(langCode);
      }
      final lang = QuranLanguages.byCode(langCode);
      return FutureBuilder<(SurahInfo, Ayah)?>(
        future: _future,
        builder: (context, snap) {
          final data = snap.data;
          if (data == null) return const SizedBox.shrink();
          final (surah, ayah) = data;
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: FirstHomeCard(
              key: const Key('home-daily-ayah'),
              onTap: () => Get.toNamed(
                AppRoutes.surahReader,
                arguments: {'surahId': ayah.surahId, 'ayahId': ayah.number},
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: FirstCardLabel(
                          'Ayah of the day'.tr,
                          icon: Icons.auto_awesome_rounded,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          '${surah.displayName} ${ayah.key}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: _body().copyWith(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    ayah.arabic,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    style: AppFonts.quranStyle(
                      size: 22,
                      height: 2.0,
                      color: const Color(0xFF3E2723),
                    ),
                  ),
                  if (ayah.translation != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      ayah.translation!,
                      textDirection: lang.isRtl
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      style: AppFonts.translationStyle(
                        lang.languageCode,
                        size: 14,
                        color: Appcolor.brown600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      );
    });
  }
}

/// Today's dua and ziyarat (by weekday).
class RecommendedTodayCard extends StatelessWidget {
  const RecommendedTodayCard({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<DuasController>()) return const SizedBox.shrink();
    final duas = Get.find<DuasController>();
    return Obx(() {
      if (duas.isLoading.value) return const SizedBox.shrink();
      final rec = DailyRecommendation.forDay(DateTime.now(), duas.all);
      if (rec.dua == null && rec.ziyarat == null) {
        return const SizedBox.shrink();
      }
      Widget link(IconData icon, String label, DuaInfo d) => InkWell(
        onTap: () => Get.toNamed(AppRoutes.duaReader, arguments: {'id': d.id}),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Icon(icon, color: Appcolor.brown600, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      d.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: _title().copyWith(fontSize: 14),
                    ),
                    Text(label, style: _body().copyWith(fontSize: 12)),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: Appcolor.brown400.withValues(alpha: 0.6),
                size: 20,
              ),
            ],
          ),
        ),
      );
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: FirstHomeCard(
          key: const Key('home-recommended-today'),
          padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FirstCardLabel(
                'Recommended today'.tr,
                icon: Icons.wb_twilight_rounded,
              ),
              const SizedBox(height: 4),
              if (rec.dua != null)
                link(
                  Icons.volunteer_activism_rounded,
                  'Dua of the day'.tr,
                  rec.dua!,
                ),
              if (rec.ziyarat != null)
                link(
                  Icons.mosque_rounded,
                  'Ziyarat of the day'.tr,
                  rec.ziyarat!,
                ),
            ],
          ),
        ),
      );
    });
  }
}
