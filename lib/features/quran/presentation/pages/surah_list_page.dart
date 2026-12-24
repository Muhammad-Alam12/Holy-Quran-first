import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/i18n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../../../core/widgets/app_backdrop.dart';
import '../../../../core/widgets/mihrab_kit.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../../domain/entities/juz.dart';
import '../../domain/entities/mushaf_pages.dart';
import '../../domain/entities/surah_info.dart';
import '../controllers/quran_controller.dart';
import '../widgets/juz_tile.dart';
import '../widgets/reader_settings_sheet.dart';

/// v1.5.0 Quran index: title with the Arabic name, Surah / Juz / Page /
/// Bookmarks tabs, the resume strip and two-column calligraphy cards. The
/// banner (when an ad loads) is pinned at the bottom, above the dock.
class SurahListPage extends GetView<QuranController> {
  const SurahListPage({super.key});

  /// Opens the reader at the first ayah of para [juz] (mid-surah too).
  static void openJuz(JuzInfo juz) => Get.toNamed(
    AppRoutes.surahReader,
    arguments: {
      'surahId': juz.startSurah,
      'ayahId': juz.startAyah,
      'juz': juz.number,
    },
  );

  static void openSurah(int id, {int? ayah}) => Get.toNamed(
    AppRoutes.surahReader,
    arguments: {'surahId': id, 'ayahId': ?ayah},
  );

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: Rd.bg(context),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              RdPageHeader(
                title: 'Al-Qur\'an'.tr,
                arabic: 'القرآن الكريم',
                actions: [
                  RdRoundButton(
                    icon: Icons.search_rounded,
                    tooltip: 'Search ayahs'.tr,
                    onPressed: () => Get.toNamed(AppRoutes.quranSearch),
                  ),
                  RdRoundButton(
                    icon: Icons.tune_rounded,
                    tooltip: 'Reading settings'.tr,
                    onPressed: ReaderSettingsSheet.show,
                  ),
                ],
              ),
              Container(
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: Rd.line(context))),
                ),
                child: TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  dividerColor: Colors.transparent,
                  indicatorColor: AppColors.accent,
                  indicatorWeight: 3,
                  labelColor: Rd.ink(context),
                  unselectedLabelColor: Rd.muted(context),
                  labelStyle: Rd.title(context, size: 14.5),
                  tabs: [
                    Tab(key: const Key('tab-surah'), text: 'Surah'.tr),
                    Tab(key: const Key('tab-para'), text: 'Juz'.tr),
                    Tab(key: const Key('tab-page'), text: 'Page'.tr),
                    Tab(key: const Key('tab-bookmarks'), text: 'Bookmarks'.tr),
                  ],
                ),
              ),
              Expanded(
                child: AppBackdrop(
                  banner: true,
                  child: TabBarView(
                    children: [
                      _SurahTab(controller),
                      const _ParaTab(),
                      const _PageTab(),
                      const _BookmarksTab(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The para that ayah [ayah] of [surah] falls in.
int juzOfAyah(int surah, int ayah) {
  var n = 1;
  for (final j in QuranJuz.all) {
    if (j.startSurah < surah ||
        (j.startSurah == surah && j.startAyah <= ayah)) {
      n = j.number;
    }
  }
  return n;
}

/// The para that ayah 1 of [surah] falls in.
int juzOfSurahStart(int surah) => juzOfAyah(surah, 1);

class _SurahTab extends StatelessWidget {
  const _SurahTab(this.controller);
  final QuranController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.surahs.isEmpty) {
        return const LoadingView();
      }
      if (controller.error.value != null) {
        return EmptyState.error(message: controller.error.value!);
      }
      final list = controller.filteredSurahs;
      final pos = controller.lastRead.value;
      final last = pos == null ? null : controller.surahById(pos.surahId);
      // Surahs grouped by the para each one starts in.
      final groups = <int, List<SurahInfo>>{};
      for (final s in list) {
        groups.putIfAbsent(juzOfSurahStart(s.id), () => []).add(s);
      }
      final w = MediaQuery.sizeOf(context).width;
      final cols = w >= 900 ? 4 : (w >= 600 ? 3 : 2);
      return CustomScrollView(
        key: const Key('surah-grid'),
        slivers: [
          if (last != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
                child: _ResumeStrip(
                  title: '@surah · Ayah @n'.trParams({
                    'surah': last.displayName,
                    'n': '${pos!.ayahId}',
                  }),
                  onTap: () =>
                      SurahListPage.openSurah(pos.surahId, ayah: pos.ayahId),
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
              child: TextField(
                onChanged: (v) => controller.surahQuery.value = v,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'Search surah by name or number'.tr,
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                ),
              ),
            ),
          ),
          if (list.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                message: 'No surah matches your search.'.tr,
                icon: Icons.search_off_rounded,
              ),
            ),
          for (final e in groups.entries) ...[
            SliverToBoxAdapter(
              child: _JuzHeader(
                from: e.key,
                to: juzOfAyah(e.value.last.id, e.value.last.totalVerses),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: 176,
                ),
                delegate: SliverChildBuilderDelegate((_, i) {
                  final s = e.value[i];
                  return SurahCard(
                    surah: s,
                    highlighted: s.id == pos?.surahId,
                    onTap: () => SurahListPage.openSurah(s.id),
                  );
                }, childCount: e.value.length),
              ),
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      );
    });
  }
}

class _JuzHeader extends StatelessWidget {
  const _JuzHeader({required this.from, required this.to});
  final int from;
  final int to;

  @override
  Widget build(BuildContext context) {
    final label = to > from
        ? 'Juz @from – @to'.trParams({'from': '$from', 'to': '$to'})
        : 'Juz @n'.trParams({'n': '$from'});
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
      child: Row(
        children: [
          Text(Rd.caps(label), style: Rd.eyebrow(context, size: 11)),
          const SizedBox(width: 12),
          Expanded(child: Container(height: 1, color: Rd.line(context))),
        ],
      ),
    );
  }
}

class _ResumeStrip extends StatelessWidget {
  const _ResumeStrip({required this.title, required this.onTap});
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: const Key('quran-resume'),
      color: Rd.tint(context),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: const BoxDecoration(
            border: BorderDirectional(
              start: BorderSide(color: AppColors.accent, width: 4),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Row(
            children: [
              const Icon(Icons.bookmark_rounded, color: AppColors.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Rd.title(context, size: 14.5),
                    ),
                    Text('Last read'.tr, style: Rd.body(context, size: 12)),
                  ],
                ),
              ),
              Text(
                'Resume'.tr,
                style: Rd.title(
                  context,
                  size: 13.5,
                  color: Rd.eyebrowColor(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A surah as a calligraphy card: number in an arch, Meccan / Medinan,
/// the Arabic name large, then the name and meaning with the ayah count.
class SurahCard extends StatelessWidget {
  const SurahCard({
    super.key,
    required this.surah,
    required this.onTap,
    this.highlighted = false,
  });
  final SurahInfo surah;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final dark = highlighted;
    final ink = dark ? Colors.white : Rd.ink(context);
    final meaning = surah.displayMeaning;
    return RdCard(
      key: Key('surah-${surah.id}'),
      onTap: onTap,
      color: dark ? Rd.espresso : null,
      borderColor: dark ? Rd.espresso : null,
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
      semanticLabel: '${surah.id}. ${surah.displayName}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ArchBadge('${surah.id}', onDark: dark),
              const SizedBox(width: 4),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    Rd.caps(surah.revelationLabel),
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Rd.eyebrow(
                      context,
                      size: 9.5,
                      color: dark ? AppColors.accent : null,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  surah.nameArabic,
                  textDirection: TextDirection.rtl,
                  style: AppFonts.arabicStyle(
                    size: 30,
                    height: 1.4,
                    color: dark ? AppColors.goldLight : ink,
                  ),
                ),
              ),
            ),
          ),
          Text(
            surah.displayName,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Rd.title(context, size: 14.5, color: ink),
          ),
          Text(
            meaning == null || meaning.isEmpty
                ? '@n ayahs'.trParams({'n': '${surah.totalVerses}'})
                : '@meaning · @n ayahs'.trParams({
                    'meaning': meaning,
                    'n': '${surah.totalVerses}',
                  }),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Rd.body(
              context,
              size: 11.5,
              color: dark ? AppColors.sand : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _ParaTab extends StatelessWidget {
  const _ParaTab();

  @override
  Widget build(BuildContext context) {
    final q = Get.find<QuranController>();
    // Rebuilt once the surah names are loaded (shown in each para's range).
    return Obx(() {
      q.surahs.length;
      return ListView.separated(
        key: const Key('para-list'),
        padding: const EdgeInsets.only(top: 8, bottom: 16),
        itemCount: QuranJuz.all.length,
        separatorBuilder: (_, _) => const SizedBox.shrink(),
        itemBuilder: (_, i) {
          final j = QuranJuz.all[i];
          return JuzTile(juz: j, onTap: () => SurahListPage.openJuz(j));
        },
      );
    });
  }
}

/// The 604 pages of the Madani mushaf; a page opens the reader at the
/// ayah it begins with.
class _PageTab extends StatelessWidget {
  const _PageTab();

  @override
  Widget build(BuildContext context) {
    final q = Get.find<QuranController>();
    final w = MediaQuery.sizeOf(context).width;
    final cols = w >= 600 ? 6 : 4;
    return Obx(() {
      q.surahs.length;
      return GridView.builder(
        key: const Key('page-grid'),
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          mainAxisExtent: 74,
        ),
        itemCount: MushafPages.count,
        itemBuilder: (_, i) {
          final (s, a) = MushafPages.starts[i];
          final info = q.surahById(s);
          return RdCard(
            key: Key('page-${i + 1}'),
            radius: 14,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            onTap: () => SurahListPage.openSurah(s, ayah: a),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('${i + 1}', style: Rd.display(context, size: 18)),
                Text(
                  info == null ? '$s:$a' : '${info.displayName} $a',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Rd.body(context, size: 10.5),
                ),
              ],
            ),
          );
        },
      );
    });
  }
}

class _BookmarksTab extends StatelessWidget {
  const _BookmarksTab();

  @override
  Widget build(BuildContext context) {
    final q = Get.find<QuranController>();
    return Obx(() {
      final keys = q.bookmarkKeys.toList()
        ..sort((a, b) {
          final pa = a.split(':').map(int.parse).toList();
          final pb = b.split(':').map(int.parse).toList();
          return pa[0] != pb[0] ? pa[0] - pb[0] : pa[1] - pb[1];
        });
      return ListView(
        key: const Key('bookmark-tab'),
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
        children: [
          if (keys.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: EmptyState(
                message:
                    'No bookmarks yet. Tap the bookmark on any ayah to save it.'
                        .tr,
                icon: Icons.bookmark_border_rounded,
              ),
            ),
          for (final k in keys)
            Builder(
              builder: (context) {
                final p = k.split(':').map(int.parse).toList();
                final info = q.surahById(p[0]);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: RdCard(
                    padding: const EdgeInsets.fromLTRB(12, 10, 16, 10),
                    onTap: () => SurahListPage.openSurah(p[0], ayah: p[1]),
                    child: Row(
                      children: [
                        ArchBadge('${p[0]}'),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '@surah · Ayah @n'.trParams({
                              'surah': L10n.surahName(
                                p[0],
                                info?.transliteration ?? '${p[0]}',
                              ),
                              'n': '${p[1]}',
                            }),
                            style: Rd.title(context),
                          ),
                        ),
                        if (info != null)
                          Text(
                            info.nameArabic,
                            textDirection: TextDirection.rtl,
                            style: AppFonts.arabicStyle(
                              size: 20,
                              color: Rd.ink(context),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              onPressed: () => Get.toNamed(AppRoutes.quranBookmarks),
              icon: const Icon(Icons.bookmarks_outlined),
              label: Text('Manage bookmarks'.tr),
            ),
          ),
        ],
      );
    });
  }
}
