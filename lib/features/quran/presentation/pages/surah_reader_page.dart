import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../../../core/constants/quran_languages.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/services/settings_service.dart';
import '../../domain/entities/juz.dart';
import '../controllers/surah_reader_controller.dart';
import '../widgets/ayah_card.dart';
import '../widgets/reader_settings_sheet.dart';
import '../widgets/surah_header.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../../../../core/widgets/mihrab_kit.dart';
import '../../../../core/theme/app_fonts.dart';

class SurahReaderPage extends GetView<SurahReaderController> {
  const SurahReaderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = controller.settings;
    return Scaffold(
      backgroundColor: Rd.bg(context),
      appBar: AppBar(
        backgroundColor: Rd.bg(context),
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: Obx(() {
          final surah = controller.surah.value;
          controller.currentAyah.value;
          if (surah == null) return Text('Holy Quran'.tr);
          final meaning = surah.info.displayMeaning;
          final juz = controller.currentJuz.number;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                surah.info.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Rd.display(context, size: 19),
              ),
              Text(
                [
                  if (meaning != null && meaning.isNotEmpty) meaning,
                  'Juz @n'.trParams({'n': '$juz'}),
                ].join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Rd.body(context, size: 11.5),
              ),
            ],
          );
        }),
        actions: [
          IconButton(
            tooltip: 'Go to ayah'.tr,
            icon: const Icon(Icons.format_list_numbered_rounded),
            onPressed: () => _showGoToAyah(context),
          ),
          Obx(() {
            final a = controller.toolbarAyah;
            final on =
                a != null && controller.quran.bookmarkKeys.contains(a.key);
            return IconButton(
              key: const Key('reader-bookmark'),
              tooltip: 'Bookmark'.tr,
              icon: Icon(
                on ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                color: on ? AppColors.accent : null,
              ),
              onPressed: a == null ? null : () => controller.toggleBookmark(a),
            );
          }),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Obx(() {
            controller.currentAyah.value; // reactive dependency
            return LinearProgressIndicator(
              value: controller.surahProgress,
              minHeight: 3,
              backgroundColor: Colors.transparent,
              color: AppColors.accent,
            );
          }),
        ),
      ),
      body: Column(
        children: [
          Obx(
            () => controller.paraMode.value && controller.surah.value != null
                ? _ParaBanner(controller: controller)
                : const SizedBox.shrink(),
          ),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(child: _page(context, s)),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 14 + MediaQuery.paddingOf(context).bottom,
                  child: Center(child: _Toolbar(controller: controller)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The manuscript page: a card with a double gold frame around the text.
  Widget _page(BuildContext context, SettingsService s) {
    final w = MediaQuery.sizeOf(context).width;
    final side = w > 820 ? (w - 780) / 2 : 10.0;
    return Container(
      margin: EdgeInsets.fromLTRB(side, 4, side, 0),
      decoration: BoxDecoration(
        color: Rd.card(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
        border: Border.all(color: Rd.line(context)),
        boxShadow: AppShadows.soft(context),
      ),
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.accent, width: 2),
            left: BorderSide(color: AppColors.accent, width: 2),
            right: BorderSide(color: AppColors.accent, width: 2),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(3, 3, 3, 0),
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: AppColors.accent.withValues(alpha: 0.5)),
              left: BorderSide(color: AppColors.accent.withValues(alpha: 0.5)),
              right: BorderSide(color: AppColors.accent.withValues(alpha: 0.5)),
            ),
          ),
          child: _body(context, s),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, SettingsService s) {
    return Obx(() {
      if (controller.isLoading.value && controller.surah.value == null) {
        return const LoadingView();
      }
      if (controller.error.value != null) {
        return EmptyState.error(message: controller.error.value!);
      }
      final surah = controller.surah.value!;
      final lang = QuranLanguages.byCode(s.translationLang.value);
      // Read reactive values here so the list rebuilds when they change.
      final arabicSize = s.arabicFontSize.value;
      final trSize = s.translationFontSize.value;
      final showTr = s.showTranslation.value;
      final showTl = s.showTransliteration.value;
      final bookmarks = controller.quran.bookmarkKeys.toSet();
      final highlighted = controller.highlightedAyah.value;
      final selected = controller.selectedAyah.value;

      return ScrollablePositionedList.builder(
        itemScrollController: controller.itemScrollController,
        itemPositionsListener: controller.positionsListener,
        padding: EdgeInsets.only(
          bottom: 96 + MediaQuery.paddingOf(context).bottom,
        ),
        itemCount: surah.ayahs.length + 2,
        itemBuilder: (context, index) {
          if (index == 0) {
            return SurahHeader(
              info: surah.info,
              bismillah: controller.bismillah.value,
              arabicFontSize: arabicSize,
            );
          }
          if (index == surah.ayahs.length + 1) {
            return _SurahNavigation(controller: controller);
          }
          final ayah = surah.ayahs[index - 1];
          final card = AyahCard(
            ayah: ayah,
            arabicFontSize: arabicSize,
            translationFontSize: trSize,
            showTranslation: showTr,
            showTransliteration: showTl,
            translationIsRtl: lang.isRtl,
            translationLangCode: lang.languageCode,
            isBookmarked: bookmarks.contains(ayah.key),
            isHighlighted: highlighted == ayah.number,
            isSelected: selected == ayah.number,
            onTap: () => controller.toggleSelected(ayah.number),
            onBookmark: () => controller.toggleBookmark(ayah),
            onCopy: () => controller.copyAyah(ayah),
            onShare: () => controller.shareAyah(ayah),
          );
          // Where a para begins inside this surah, say so above the ayah.
          final starts = QuranJuz.startingAt(surah.info.id, ayah.number);
          if (starts == null) return card;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ParaMarker(juz: starts),
              card,
            ],
          );
        },
      );
    });
  }

  Future<void> _showGoToAyah(BuildContext context) async {
    final surah = controller.surah.value;
    if (surah == null) return;
    final textCtrl = TextEditingController();
    final result = await Get.dialog<int>(
      AlertDialog(
        title: Text('Go to ayah'.tr),
        content: TextField(
          controller: textCtrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: '1 – ${surah.info.totalVerses}',
          ),
          onSubmitted: (v) => Get.back(result: int.tryParse(v)),
        ),
        actions: [
          TextButton(onPressed: Get.back, child: Text('Cancel'.tr)),
          FilledButton(
            onPressed: () => Get.back(result: int.tryParse(textCtrl.text)),
            child: Text('Go'.tr),
          ),
        ],
      ),
    );
    if (result != null && result >= 1 && result <= surah.ayahs.length) {
      controller.scrollToAyah(result);
    }
  }
}

class _SurahNavigation extends StatelessWidget {
  const _SurahNavigation({required this.controller});

  final SurahReaderController controller;

  @override
  Widget build(BuildContext context) {
    final id = controller.surah.value?.info.id ?? 1;
    final next = controller.hasNext ? controller.quran.surahById(id + 1) : null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (controller.hasNext)
            Material(
              color: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: AppColors.accent.withValues(alpha: 0.7),
                ),
              ),
              child: InkWell(
                key: const Key('reader-next-surah'),
                borderRadius: BorderRadius.circular(16),
                onTap: controller.nextSurah,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Row(
                    children: [
                      Text(
                        'Next surah'.tr,
                        style: Rd.body(context, size: 12.5),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          next?.displayName ?? '${id + 1}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Rd.title(context, size: 15),
                        ),
                      ),
                      if (next != null)
                        Text(
                          next.nameArabic,
                          textDirection: TextDirection.rtl,
                          style: AppFonts.arabicStyle(
                            size: 22,
                            color: AppColors.goldDeep,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          if (controller.hasPrevious)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: controller.previousSurah,
                icon: const Icon(Icons.chevron_left_rounded),
                label: Text('Previous surah'.tr),
              ),
            ),
        ],
      ),
    );
  }
}

/// The reader's floating toolbar: Listen to the selected (or top) ayah,
/// where you are, translation on/off, text size, Ask AI and share.
class _Toolbar extends StatelessWidget {
  const _Toolbar({required this.controller});
  final SurahReaderController controller;

  @override
  Widget build(BuildContext context) {
    final s = controller.settings;
    return Obx(() {
      final surah = controller.surah.value;
      controller.selectedAyah.value;
      final a = controller.toolbarAyah;
      final lang = QuranLanguages.byCode(s.translationLang.value);
      return RdFloatingToolbar(
        key: const Key('reader-toolbar'),
        playIcon: Icons.play_arrow_rounded,
        playTooltip: 'Listen'.tr,
        onPlay: () {
          if (a != null) AyahCard.speak(a, lang.languageCode);
        },
        label: surah == null || a == null
            ? ''
            : 'Ayah @n of @total'.trParams({
                'n': '${a.number}',
                'total': '${surah.ayahs.length}',
              }),
        actions: [
          RdToolbarButton(
            icon: s.showTranslation.value
                ? Icons.translate_rounded
                : Icons.g_translate_outlined,
            tooltip: 'Show translation'.tr,
            onPressed: () => s.setShowTranslation(!s.showTranslation.value),
          ),
          RdToolbarButton(
            icon: Icons.text_fields_rounded,
            tooltip: 'Reading settings'.tr,
            onPressed: ReaderSettingsSheet.show,
          ),
          RdToolbarButton(
            icon: Icons.auto_awesome_rounded,
            tooltip: 'Ask AI'.tr,
            onPressed: a == null ? null : () => AyahCard.askAi(a),
          ),
          RdToolbarButton(
            icon: Icons.ios_share_rounded,
            tooltip: 'Share'.tr,
            onPressed: a == null ? null : () => controller.shareAyah(a),
          ),
        ],
      );
    });
  }
}

/// Para mode: the para being read, its start and end, previous / next.
class _ParaBanner extends StatelessWidget {
  const _ParaBanner({required this.controller});
  final SurahReaderController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Obx(() {
      controller.currentAyah.value;
      final j = controller.currentJuz;
      return Material(
        key: const Key('para-banner'),
        color: theme.colorScheme.primary.withValues(alpha: 0.08),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 4, 4, 4),
          child: Row(
            children: [
              Icon(
                Icons.auto_stories_rounded,
                size: 18,
                color: theme.colorScheme.tertiary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Para @number · @from – @to'.trParams({
                    'number': '${j.number}',
                    'from': j.startKey,
                    'to': j.endKey,
                  }),
                  key: const Key('para-banner-text'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Previous para'.tr,
                visualDensity: VisualDensity.compact,
                onPressed: j.number > 1
                    ? () => controller.openJuz(j.number - 1)
                    : null,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              IconButton(
                key: const Key('next-para'),
                tooltip: 'Next para'.tr,
                visualDensity: VisualDensity.compact,
                onPressed: j.number < 30
                    ? () => controller.openJuz(j.number + 1)
                    : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
        ),
      );
    });
  }
}

/// "Para 3 begins" divider above the first ayah of a para.
class _ParaMarker extends StatelessWidget {
  const _ParaMarker({required this.juz});
  final JuzInfo juz;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gold = theme.colorScheme.tertiary;
    return Padding(
      key: Key('para-marker-${juz.number}'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: Row(
        children: [
          Expanded(child: Divider(color: gold.withValues(alpha: 0.6))),
          Flexible(
            flex: 3,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: gold.withValues(alpha: 0.7)),
                color: gold.withValues(alpha: 0.12),
              ),
              child: Text(
                'Para @number begins · @title'.trParams({
                  'number': '${juz.number}',
                  'title': juz.name,
                }),
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          Expanded(child: Divider(color: gold.withValues(alpha: 0.6))),
        ],
      ),
    );
  }
}
