import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/i18n/l10n.dart';
import '../../../../core/services/settings_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../../../core/widgets/reader_actions.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../../../../core/widgets/mihrab_kit.dart';
import '../../data/dua_models.dart';
import '../controllers/dua_reader_controller.dart';
import '../controllers/duas_controller.dart';
import '../widgets/dua_line_view.dart';
import '../widgets/dua_settings_sheet.dart';

class DuaReaderPage extends GetView<DuaReaderController> {
  const DuaReaderPage({super.key});

  /// Text for copy/share: what is shown on screen plus its source.
  String _plain(DuaText t, DuaInfo? info) {
    final s = Get.find<SettingsService>();
    final m = info?.meta;
    return [
      info?.title ?? t.name,
      for (final l in t.lines)
        [
          if (s.showArabic.value) l.arabic,
          if (s.showTransliteration.value) l.transliteration,
          if (s.showEnglishTr ||
              (s.showUrduTr &&
                  !L10n.isUrdu &&
                  l.isRecited &&
                  (l.urdu?.isEmpty ?? true)))
            l.english,
          if (s.showUrduTr) l.urdu,
        ].whereType<String>().join('\n'),
      [
        '${'Source'.tr}: ${info?.sourceLabel ?? ''}',
        if (m?.sourceBook != null) m!.sourceBookText!,
        if (m?.sourceUrl != null) m!.sourceUrl!,
        if (s.showUrduTr && info?.urduBadge != null) info!.urduBadge!.tr,
        '— ${'Shared from @app'.trParams({'app': L10n.appName})}',
      ].join('\n'),
    ].where((e) => e.trim().isNotEmpty).join('\n\n');
  }

  WholeText? _whole() {
    final t = controller.text.value;
    if (t == null) return null;
    return WholeText.join(
      arabic: t.lines.map((l) => l.arabic),
      urdu: t.lines.map((l) => l.urdu),
      english: t.lines.map((l) => l.english),
    );
  }

  String? _aiPrompt(DuaInfo? info) {
    final name = info?.name ?? controller.text.value?.name;
    if (name == null) return null;
    return 'Tell me about "@name": its meaning, when it is recited and its virtues.'
        .trParams({'name': name});
  }

  @override
  Widget build(BuildContext context) {
    final lib = Get.find<DuasController>();
    final info = lib.byId(controller.duaId);
    return Scaffold(
      backgroundColor: Rd.bg(context),
      appBar: AppBar(
        backgroundColor: Rd.bg(context),
        surfaceTintColor: Colors.transparent,
        actions: [
          Obx(() {
            final fav = lib.isFavourite(controller.duaId);
            return IconButton(
              tooltip: 'Favourite'.tr,
              icon: Icon(
                fav ? Icons.star_rounded : Icons.star_border_rounded,
                color: fav ? AppColors.accent : null,
              ),
              onPressed: () => lib.toggleFavourite(controller.duaId),
            );
          }),
          PopupMenuButton<String>(
            tooltip: 'More'.tr,
            onSelected: (v) async {
              final t = controller.text.value;
              if (t == null) return;
              switch (v) {
                case 'copy':
                  await Clipboard.setData(ClipboardData(text: _plain(t, info)));
                  Get.snackbar(
                    'Copied'.tr,
                    info?.title ?? t.name,
                    snackPosition: SnackPosition.BOTTOM,
                  );
                case 'share':
                  await SharePlus.instance.share(
                    ShareParams(text: _plain(t, info)),
                  );
                case 'listen':
                  final w = _whole();
                  if (w != null && !w.isEmpty) {
                    await showWholeTextSheet(info?.title ?? t.name, w);
                  }
                case 'settings':
                  DuaSettingsSheet.show();
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'listen', child: Text('Listen'.tr)),
              PopupMenuItem(value: 'copy', child: Text('Copy all'.tr)),
              PopupMenuItem(
                value: 'share',
                child: Text('Share with source'.tr),
              ),
              PopupMenuItem(
                value: 'settings',
                child: Text('Reading settings'.tr),
              ),
            ],
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const LoadingView();
        }
        final t = controller.text.value;
        if (t == null) {
          return Center(
            child: Text((controller.error.value ?? 'Not found').tr),
          );
        }
        return _DuaTimeline(
          controller: controller,
          text: t,
          info: info,
          onListen: () {
            final w = _whole();
            if (w != null && !w.isEmpty) {
              showWholeTextSheet(info?.title ?? t.name, w);
            }
          },
          onAskAi: () {
            final p = _aiPrompt(info);
            if (p != null) AskAiAction.open(p);
          },
        );
      }),
    );
  }
}

/// v1.5.0 dua reader: the title block, the language chips, the lines on a
/// numbered timeline and the floating toolbar (listen, line n of N, next
/// line, text size, Ask AI).
class _DuaTimeline extends StatefulWidget {
  const _DuaTimeline({
    required this.controller,
    required this.text,
    required this.info,
    required this.onListen,
    required this.onAskAi,
  });
  final DuaReaderController controller;
  final DuaText text;
  final DuaInfo? info;
  final VoidCallback onListen;
  final VoidCallback onAskAi;

  @override
  State<_DuaTimeline> createState() => _DuaTimelineState();
}

class _DuaTimelineState extends State<_DuaTimeline> {
  final _scroll = ItemScrollController();
  final _positions = ItemPositionsListener.create();
  final _current = 0.obs; // 0-based line index at the top

  @override
  void initState() {
    super.initState();
    _positions.itemPositions.addListener(_onScroll);
  }

  @override
  void dispose() {
    _positions.itemPositions.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    final visible = _positions.itemPositions.value.where(
      (p) => p.index > 0 && p.itemTrailingEdge > 0.12,
    );
    if (visible.isEmpty) return;
    final top = visible
        .reduce((a, b) => a.itemLeadingEdge < b.itemLeadingEdge ? a : b)
        .index;
    _current.value = (top - 1).clamp(0, widget.text.lines.length - 1);
  }

  void _next() {
    final n = (_current.value + 1).clamp(0, widget.text.lines.length - 1);
    if (_scroll.isAttached) {
      _scroll.scrollTo(
        index: n + 1,
        duration: const Duration(milliseconds: 350),
        alignment: 0.05,
      );
    }
    _current.value = n;
  }

  @override
  Widget build(BuildContext context) {
    final s = Get.find<SettingsService>();
    final t = widget.text;
    final info = widget.info;
    final c = widget.controller;
    final w = MediaQuery.sizeOf(context).width;
    final side = w > 820 ? (w - 780) / 2 : 0.0;
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    final focus = c.focusLine;
    final initial = focus == null ? 0 : (focus + 1).clamp(0, t.lines.length);
    return Stack(
      children: [
        Positioned.fill(
          child: Obx(() {
            final mode = s.duaTranslation.value;
            final urduMissing = s.showUrduTr && !t.hasUrdu;
            // Urdu UI never falls back to English on its own.
            final urduUi = L10n.isUrdu;
            final arabicSize = s.arabicFontSize.value;
            final trSize = s.translationFontSize.value;
            final showTl = s.showTransliteration.value;
            final showTr = s.showTranslation.value;
            final showAr = s.showArabic.value;
            final current = _current.value;
            return ScrollablePositionedList.builder(
              itemScrollController: _scroll,
              itemPositionsListener: _positions,
              initialScrollIndex: initial,
              padding: EdgeInsets.fromLTRB(side, 0, side, 110 + bottomPad),
              itemCount: t.lines.length + 1,
              itemBuilder: (_, i) {
                if (i == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (info != null)
                        _TitleBlock(info: info, lines: t.lines.length),
                      const _LanguageChips(),
                      _AboutCard(
                        info: info,
                        urduMissing: urduMissing,
                        urduShown: s.showUrduTr && t.hasUrdu,
                      ),
                    ],
                  );
                }
                final line = t.lines[i - 1];
                final view = DuaLineView(
                  line: line,
                  flat: true,
                  active: i - 1 == current || i - 1 == focus,
                  arabicSize: arabicSize,
                  translationSize: trSize,
                  showTransliteration: showTl,
                  showTranslation: showTr,
                  translationMode: urduMissing && !urduUi ? 'en' : mode,
                  showArabic: showAr,
                  showMissingNote: !urduMissing,
                );
                return _TimelineRow(
                  number: line.number,
                  active: i - 1 == current,
                  first: i == 1,
                  last: i == t.lines.length,
                  child: view,
                );
              },
            );
          }),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 14 + bottomPad,
          child: Center(
            child: Obx(
              () => RdFloatingToolbar(
                key: const Key('dua-toolbar'),
                playIcon: Icons.play_arrow_rounded,
                playTooltip: 'Listen'.tr,
                onPlay: widget.onListen,
                label: 'Line @n / @total'.trParams({
                  'n': '${_current.value + 1}',
                  'total': '${t.lines.length}',
                }),
                actions: [
                  RdToolbarButton(
                    icon: Icons.skip_next_rounded,
                    tooltip: 'Next line'.tr,
                    onPressed: _next,
                  ),
                  RdToolbarButton(
                    icon: Icons.text_fields_rounded,
                    tooltip: 'Reading settings'.tr,
                    onPressed: DuaSettingsSheet.show,
                  ),
                  RdToolbarButton(
                    icon: Icons.auto_awesome_rounded,
                    tooltip: 'Ask AI'.tr,
                    onPressed: widget.onAskAi,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Line number on a gold timeline at the start of each line.
class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.number,
    required this.active,
    required this.first,
    required this.last,
    required this.child,
  });
  final String? number;
  final bool active;
  final bool first;
  final bool last;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final gold = AppColors.accent.withValues(alpha: 0.55);
    // A Stack instead of IntrinsicHeight: the selectable Arabic text
    // cannot report an intrinsic height.
    return Stack(
      children: [
        PositionedDirectional(
          start: 22,
          top: first ? 20 : 0,
          bottom: last ? null : 0,
          height: last ? 20 : null,
          width: 1.4,
          child: Container(color: gold),
        ),
        PositionedDirectional(
          start: 9,
          top: 8,
          child: number != null
              ? Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active ? AppColors.accent : Rd.bg(context),
                    border: Border.all(color: AppColors.accent, width: 1.4),
                  ),
                  child: FittedBox(
                    child: Padding(
                      padding: const EdgeInsets.all(3),
                      child: Text(
                        number!,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: active ? AppColors.midnight : Rd.ink(context),
                        ),
                      ),
                    ),
                  ),
                )
              : Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.fromLTRB(9, 9, 9, 0),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.accent,
                  ),
                ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 46, end: 10),
          child: child,
        ),
      ],
    );
  }
}

/// The text's Arabic name large, its name as a gold eyebrow, who taught it,
/// when it is recited and its length, and a gold ornament.
class _TitleBlock extends StatelessWidget {
  const _TitleBlock({required this.info, required this.lines});
  final DuaInfo info;
  final int lines;

  @override
  Widget build(BuildContext context) {
    final arabic = info.nameArabic;
    final m = info.meta;
    final meta = [
      ?(m.attributedToText ?? m.masumName),
      ?m.occasionText,
      '@n lines'.trParams({'n': '$lines'}),
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Column(
        children: [
          if (arabic != null && arabic.isNotEmpty)
            Text(
              arabic,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: AppFonts.arabicStyle(
                size: 40,
                height: 1.5,
                color: Rd.ink(context),
              ),
            ),
          Text(
            Rd.caps(info.title),
            textAlign: TextAlign.center,
            style: Rd.eyebrow(context, size: 13),
          ),
          const SizedBox(height: 4),
          Text(
            meta,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: Rd.body(context, size: 12.5),
          ),
          const SizedBox(height: 12),
          const RdOrnament(width: 240),
        ],
      ),
    );
  }
}

/// Arabic / Transliteration / English / Urdu toggles (Reading settings).
class _LanguageChips extends StatelessWidget {
  const _LanguageChips();

  @override
  Widget build(BuildContext context) {
    final s = Get.find<SettingsService>();
    return Obx(() {
      final chips = [
        (
          'Arabic'.tr,
          s.showArabic.value,
          () => s.setShowArabic(!s.showArabic.value),
        ),
        (
          'Transliteration'.tr,
          s.showTransliteration.value,
          () => s.setShowTransliteration(!s.showTransliteration.value),
        ),
        (
          'English'.tr,
          s.showEnglishTr,
          () =>
              s.setTranslations(english: !s.showEnglishTr, urdu: s.showUrduTr),
        ),
        (
          'اردو',
          s.showUrduTr,
          () =>
              s.setTranslations(english: s.showEnglishTr, urdu: !s.showUrduTr),
        ),
      ];
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Wrap(
          key: const Key('dua-language-chips'),
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (label, on, tap) in chips)
              _ToggleChip(label: label, on: on, onTap: tap),
          ],
        ),
      );
    });
  }
}

class _ToggleChip extends StatelessWidget {
  const _ToggleChip({
    required this.label,
    required this.on,
    required this.onTap,
  });
  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: on,
      button: true,
      child: Material(
        color: on ? Rd.tint(context) : Colors.transparent,
        shape: StadiumBorder(
          side: BorderSide(
            color: on
                ? AppColors.accent
                : AppColors.accent.withValues(alpha: 0.35),
            width: on ? 1.4 : 1,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            child: Text(
              label,
              style: Rd.title(
                context,
                size: 13,
                color: on ? Rd.ink(context) : Rd.muted(context),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Source, attribution and occasion for the open text.
class _AboutCard extends StatelessWidget {
  const _AboutCard({
    required this.info,
    required this.urduMissing,
    this.urduShown = false,
  });
  final DuaInfo? info;
  final bool urduMissing;
  final bool urduShown;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final i = info;
    if (i == null) return const SizedBox.shrink();
    final m = i.meta;
    Widget row(IconData icon, String label, String? value) => value == null
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 16, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '$label: ',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextSpan(text: value),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
    return PremiumCard(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        shape: const Border(),
        leading: const IconBadge(
          Icons.menu_book_outlined,
          size: 36,
          iconSize: 19,
        ),
        title: Text(i.title, style: theme.textTheme.titleSmall),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              !urduMissing
                  ? 'Source & details'.tr
                  : L10n.isUrdu
                  ? 'Urdu translation of this text is not available yet. English can be turned on in Reading settings.'
                        .tr
                  : 'Urdu not available for this text yet; showing English'.tr,
              style: theme.textTheme.bodySmall,
            ),
            if (urduShown && i.urduBadge != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: InfoBadge(
                  i.urduBadge!.tr,
                  icon: Icons.translate_rounded,
                ),
              ),
          ],
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          row(Icons.person_outline, 'Related to'.tr, m.masumName),
          row(
            Icons.record_voice_over_outlined,
            'Attribution'.tr,
            m.attributedToText,
          ),
          row(Icons.event_outlined, 'When to recite'.tr, m.occasionText),
          row(Icons.library_books_outlined, 'Source book'.tr, m.sourceBookText),
          row(Icons.link_rounded, 'Reference'.tr, m.sourceUrl),
          if (m.note != null) row(Icons.info_outline, 'Note'.tr, m.noteText),
          row(Icons.dataset_outlined, 'Text'.tr, i.sourceLabel),
          if (i.urduNote != null)
            row(Icons.translate_rounded, 'Urdu'.tr, i.urduNote),
          if (m.isEmpty)
            row(
              Icons.help_outline,
              'Status'.tr,
              'Attribution and source book not yet verified for this text.'.tr,
            ),
        ],
      ),
    );
  }
}
