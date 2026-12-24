import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../../../core/i18n/l10n.dart';
import '../../data/dua_models.dart';
import '../controllers/duas_controller.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../widgets/dua_tile.dart';
import '../../../../core/widgets/app_backdrop.dart';
import '../../../../core/widgets/mihrab_kit.dart';
import '../../../../core/services/settings_service.dart';
import '../../../../core/utils/hijri_utils.dart';
import '../../../home/daily_recommendation.dart';

/// v1.5.0 Duas & Ziyarat: title with the Arabic name, filter chips,
/// tonight's text, the collections bento, popular texts, then every
/// collection and the complete library (as before). The banner is pinned
/// at the bottom, above the dock.
class DuasHomePage extends GetView<DuasController> {
  const DuasHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final args = (Get.arguments as Map?) ?? const {};
    final title = args['title'] as String? ?? 'Duas & Ziyarat'.tr;
    return Scaffold(
      backgroundColor: Rd.bg(context),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            RdPageHeader(
              title: title,
              arabic: 'الأدعية والزيارات',
              actions: [
                RdRoundButton(
                  icon: Icons.history_rounded,
                  tooltip: 'Reading history'.tr,
                  onPressed: () => Get.toNamed(
                    AppRoutes.duaList,
                    arguments: {'history': true},
                  ),
                ),
                RdRoundButton(
                  icon: Icons.star_outline_rounded,
                  tooltip: 'Favourites'.tr,
                  onPressed: () => Get.toNamed(
                    AppRoutes.duaList,
                    arguments: {'favourites': true},
                  ),
                ),
              ],
            ),
            Expanded(
              child: AppBackdrop(
                banner: true,
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const LoadingView();
                  }
                  if (controller.error.value != null) {
                    return Center(child: Text(controller.error.value!.tr));
                  }
                  final q = controller.query.value;
                  final search = Padding(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 4),
                    child: TextField(
                      onChanged: (v) => controller.query.value = v,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        isDense: true,
                        hintText:
                            'Search duas & ziyarat (e.g. Kumayl, Ashura)'.tr,
                        prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      ),
                    ),
                  );
                  if (q.trim().isNotEmpty) {
                    final results = controller.search(q);
                    return Column(
                      children: [
                        search,
                        Expanded(
                          child: results.isEmpty
                              ? EmptyState(
                                  message: 'Nothing matches your search.'.tr,
                                )
                              : ListView.separated(
                                  itemCount: results.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox.shrink(),
                                  itemBuilder: (_, i) => DuaTile(
                                    dua: results[i],
                                    showCategory: true,
                                  ),
                                ),
                        ),
                      ],
                    );
                  }
                  final recent = controller.recentItems;
                  final cats = controller.categories;
                  final extra = cats
                      .where((k) => !DuaSections.known.contains(k))
                      .toList();
                  Widget group(String title, List<String> keys) {
                    final present = keys
                        .where((k) => controller.countIn(k) > 0)
                        .toList();
                    if (present.isEmpty) return const SizedBox.shrink();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            4,
                            12,
                            4,
                            8,
                          ),
                          child: Text(
                            Rd.caps(title.tr),
                            style: Rd.eyebrow(context, size: 11),
                          ),
                        ),
                        for (final k in present)
                          _CategoryCard(
                            category: DuaCategory.byKey(k),
                            count: controller.countIn(k),
                          ),
                      ],
                    );
                  }

                  final urdu = L10n.isUrdu;
                  return ListView(
                    key: const Key('duas-scroll'),
                    padding: const EdgeInsets.only(bottom: 24),
                    children: [
                      search,
                      const _FilterChips(),
                      const _TonightTile(),
                      RdSectionHeader(
                        'Collections'.tr,
                        action: 'All @n'.trParams({
                          'n': '${controller.collections.length}',
                        }),
                        actionKey: const Key('duas-all-collections'),
                        onAction: () => _AllCollectionsSheet.show(context),
                      ),
                      const _CollectionsBento(),
                      RdSectionHeader('Popular'.tr),
                      const _PopularCarousel(),
                      if (recent.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
                          child: _ContinueCard(dua: recent.first),
                        ),
                        if (recent.length > 1)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final d in recent.skip(1).take(6))
                                  ActionChip(
                                    avatar: const Icon(
                                      Icons.history_rounded,
                                      size: 18,
                                    ),
                                    label: Text(d.title),
                                    onPressed: () => Get.toNamed(
                                      AppRoutes.duaReader,
                                      arguments: {'id': d.id},
                                    ),
                                  ),
                              ],
                            ),
                          ),
                      ],
                      RdSectionHeader('Explore'.tr),
                      const _ExploreRow(),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Curated collections (organised, ordered views;
                            // every text also stays in its library section).
                            for (final (g, label) in DuaCollection.groups)
                              if (controller.collections.any(
                                (c) => c.group == g,
                              )) ...[
                                SectionTitle(label.tr),
                                for (final c in controller.collections.where(
                                  (c) => c.group == g,
                                ))
                                  _CollectionCard(collection: c, urdu: urdu),
                              ],
                            // The complete library, exactly as in v0.2.8.
                            SectionTitle('Library sections'.tr),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                              child: Text(
                                'Every text, in the sections of the source collections'
                                    .tr,
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                            for (final (title, keys) in DuaSections.groups)
                              group(title, keys),
                            if (extra.isNotEmpty) group('More', extra),
                            const SizedBox(height: 16),
                            Text(
                              'Arabic, transliteration and English translation from Ahlul Bayt Treasures (open dataset of the duas in Mafatih al-Jinan and Sahifa Sajjadiya). Urdu appears wherever an Urdu translation is bundled, with its review status.'
                                  .tr,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface.withValues(
                                  alpha: 0.6,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _openCollection(String key) =>
    Get.toNamed(AppRoutes.duaList, arguments: {'collection': key});

void _openCategory(String key) =>
    Get.toNamed(AppRoutes.duaList, arguments: {'category': key});

/// The Hijri month's dua section (Rajab, Sha'ban, Ramadhan, Muharram,
/// Dhul Hijjah), or null in other months.
String? monthCategory(int hMonth) => switch (hMonth) {
  1 || 2 || 10 => 'muharram_eid',
  7 => 'rajab',
  8 => 'shaban',
  9 => 'ramadhan',
  12 => 'dhulhijjah',
  _ => null,
};

class _FilterChips extends StatelessWidget {
  const _FilterChips();

  @override
  Widget build(BuildContext context) {
    final s = Get.find<SettingsService>();
    final h = HijriUtils.fromGregorian(
      DateTime.now(),
      adjustment: s.hijriAdjustment.value,
    );
    final month = monthCategory(h.hMonth);
    final chips = <(String, VoidCallback?)>[
      ('For you'.tr, null),
      ('Daily'.tr, () => _openCollection('daily')),
      ('Famous'.tr, () => _openCategory('famous')),
      ('Ziyarat'.tr, () => _openCategory('ziyarat')),
      ('Sahifa'.tr, () => _openCategory('sahifa')),
      if (month != null)
        (DuaCategory.byKey(month).title.tr, () => _openCategory(month)),
    ];
    return SizedBox(
      height: 52,
      child: ListView.separated(
        key: const Key('duas-chips'),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 6),
        itemCount: chips.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) => RdChip(
          label: chips[i].$1,
          selected: chips[i].$2 == null,
          onTap: chips[i].$2 ?? () {},
        ),
      ),
    );
  }
}

/// Tonight's text: Dua Kumayl on Thursday night (Laylat al-Jumu'ah),
/// otherwise the dua of the day.
class _TonightTile extends GetView<DuasController> {
  const _TonightTile();

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final thursday = now.weekday == DateTime.thursday;
    final kumayl = controller.all.firstWhereOrNull(
      (d) => d.name == 'Dua Kumayl',
    );
    final rec = DailyRecommendation.forDay(now, controller.all);
    final d = thursday && kumayl != null ? kumayl : rec.dua;
    if (d == null) return const SizedBox.shrink();
    final eyebrow = thursday && kumayl != null
        ? 'Tonight · Laylat al-Jumu\'ah'.tr
        : 'Dua of the day'.tr;
    final desc = d.meta.attributedToText;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
      child: RdCard(
        key: const Key('duas-tonight'),
        color: Rd.tint(context),
        padding: EdgeInsets.zero,
        onTap: () => Get.toNamed(AppRoutes.duaReader, arguments: {'id': d.id}),
        // Grows with large text instead of overflowing (min 176 dp).
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 176),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      18,
                      16,
                      8,
                      16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          Rd.caps(eyebrow),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Rd.eyebrow(context, color: AppColors.mourning),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          d.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Rd.display(context, size: 22),
                        ),
                        Text(
                          [
                            ?desc,
                            '@n lines'.trParams({'n': '${d.lines}'}),
                          ].join(' · '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Rd.body(context, size: 12),
                        ),
                        const Spacer(),
                        const SizedBox(height: 10),
                        FilledButton.icon(
                          onPressed: () => Get.toNamed(
                            AppRoutes.duaReader,
                            arguments: {'id': d.id},
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: Rd.espresso,
                            foregroundColor: AppColors.goldLight,
                            visualDensity: VisualDensity.compact,
                          ),
                          icon: const Icon(Icons.play_arrow_rounded, size: 18),
                          label: Text('Begin reading'.tr),
                        ),
                      ],
                    ),
                  ),
                ),
                if ((d.nameArabic ?? '').isNotEmpty)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 14, top: 14),
                    child: SizedBox(
                      width: 104,
                      child: CustomPaint(
                        painter: MihrabOutlinePainter(
                          color: AppColors.accent,
                          fill: Rd.card(context),
                          shoulder: 0.45,
                          inner: 7,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(8, 34, 8, 8),
                          child: Center(
                            child: Text(
                              d.nameArabic!,
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                              maxLines: 3,
                              style: AppFonts.arabicStyle(
                                size: 24,
                                height: 1.35,
                                color: Rd.ink(context),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CollectionsBento extends GetView<DuasController> {
  const _CollectionsBento();

  @override
  Widget build(BuildContext context) {
    final urdu = L10n.isUrdu;
    DuaCollection? c(String k) => controller.collectionByKey(k);
    Widget tile(
      String key, {
      bool dark = false,
      bool tall = false,
      String? arabic,
      String? eyebrow,
    }) {
      final col = c(key);
      if (col == null) return const SizedBox.shrink();
      final ink = dark ? Colors.white : Rd.ink(context);
      return RdCard(
        key: Key('bento-$key'),
        color: dark
            ? (Rd.isDark(context) ? AppColors.mocha : AppColors.primary)
            : (tall ? Rd.tint(context) : null),
        borderColor: dark ? Colors.transparent : null,
        padding: const EdgeInsets.all(14),
        onTap: () => _openCollection(key),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (eyebrow != null)
              Text(Rd.caps(eyebrow), maxLines: 2, style: Rd.eyebrow(context))
            else
              Row(
                children: [
                  RdIconWell(
                    DuaCollection.iconFor(col.icon),
                    onDark: dark,
                    size: 38,
                  ),
                  const Spacer(),
                  Text(
                    '${col.ids.length}',
                    style: Rd.display(
                      context,
                      size: 22,
                      color: dark ? AppColors.accent : AppColors.goldDeep,
                    ),
                  ),
                ],
              ),
            if (arabic != null)
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      arabic,
                      textAlign: TextAlign.end,
                      textDirection: TextDirection.rtl,
                      style: AppFonts.arabicStyle(
                        size: 30,
                        height: 1.5,
                        color: AppColors.goldDeep,
                      ),
                    ),
                  ),
                ),
              )
            else
              const Spacer(),
            Text(
              col.title(urdu),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Rd.title(context, size: 14.5, color: ink),
            ),
            Text(
              tall
                  ? '@n supplications'.trParams({'n': '${col.ids.length}'})
                  : col.subtitle(urdu),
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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        children: [
          SizedBox(
            height: 232,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: tile(
                    'sahifa',
                    tall: true,
                    arabic: 'الصحيفة\nالسجادية',
                    eyebrow: 'Imam Zayn al-Abidin (a)'.tr,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: tile('daily')),
                      const SizedBox(height: 12),
                      Expanded(child: tile('famous', dark: true)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 112,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tile('ziyarat_masumeen')),
                const SizedBox(width: 12),
                Expanded(child: tile('amal')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Well-known texts (the curated "Famous Duas" collection, in its order).
class _PopularCarousel extends GetView<DuasController> {
  const _PopularCarousel();

  @override
  Widget build(BuildContext context) {
    final items = controller.inCollection('famous').take(8).toList();
    if (items.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 132,
      child: ListView.separated(
        key: const Key('duas-popular'),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final d = items[i];
          return SizedBox(
            width: 150,
            child: RdCard(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              onTap: () =>
                  Get.toNamed(AppRoutes.duaReader, arguments: {'id': d.id}),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${i + 1}',
                    style: Rd.display(context, size: 18, color: AppColors.sand),
                  ),
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Text(
                        d.nameArabic ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.rtl,
                        style: AppFonts.arabicStyle(
                          size: 19,
                          color: Rd.ink(context),
                        ),
                      ),
                    ),
                  ),
                  Text(
                    d.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Rd.title(context, size: 13.5),
                  ),
                  Text(
                    '@n lines'.trParams({'n': '${d.lines}'}),
                    style: Rd.body(context, size: 11),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// 14 Masumeen, By Masoom, Islamic calendar and the a'mal of the months.
class _ExploreRow extends StatelessWidget {
  const _ExploreRow();

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.auto_awesome_rounded, '14 Masumeen'.tr, AppRoutes.masumeen),
      (Icons.star_rounded, 'By Masoom'.tr, AppRoutes.byMasum),
      (Icons.event_note_rounded, 'Islamic Calendar'.tr, AppRoutes.calendar),
      (Icons.nightlight_round, 'A\'mal of the months'.tr, AppRoutes.amal),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2.7,
        children: [
          for (final (icon, title, route) in items)
            RdCard(
              key: Key('duas-explore-$route'),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              radius: 18,
              onTap: () => Get.toNamed(route),
              child: Row(
                children: [
                  RdIconWell(icon, size: 34),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Rd.title(context, size: 13),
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

class _AllCollectionsSheet extends GetView<DuasController> {
  const _AllCollectionsSheet();

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Rd.bg(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _AllCollectionsSheet(),
  );

  @override
  Widget build(BuildContext context) {
    final urdu = L10n.isUrdu;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: EdgeInsets.fromLTRB(
          18,
          8,
          18,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          RdSectionHeader(
            'Collections'.tr,
            padding: const EdgeInsets.fromLTRB(2, 12, 2, 8),
          ),
          for (final c in controller.collections)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: RdIconWell(DuaCollection.iconFor(c.icon), size: 38),
              title: Text(c.title(urdu), style: Rd.title(context)),
              subtitle: Text(
                c.subtitle(urdu),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Rd.body(context),
              ),
              trailing: Text('${c.ids.length}', style: Rd.title(context)),
              onTap: () {
                Get.back<void>();
                _openCollection(c.key);
              },
            ),
        ],
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.dua});
  final DuaInfo dua;

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: AppColors.accent,
          child: Icon(Icons.play_arrow_rounded, color: Colors.white),
        ),
        title: Text(
          'Continue reading'.tr,
          style: Theme.of(context).textTheme.labelMedium,
        ),
        subtitle: Text(
          dua.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () =>
            Get.toNamed(AppRoutes.duaReader, arguments: {'id': dua.id}),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category, required this.count});
  final DuaCategory category;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: PremiumCard(
        padding: EdgeInsets.zero,
        child: InkWell(
          onTap: () => Get.toNamed(
            AppRoutes.duaList,
            arguments: {'category': category.key},
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                StarNumber(count, size: 44),
                const SizedBox(width: 14),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.title.tr,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (category.subtitle.isNotEmpty)
                        Text(
                          category.subtitle.tr,
                          style: theme.textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Long Arabic names wrap on narrow phones instead of
                // pushing the row off screen.
                Flexible(
                  flex: 2,
                  child: Text(
                    category.arabic,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      fontFamily: AppFonts.arabic,
                      fontSize: 16,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CollectionCard extends StatelessWidget {
  const _CollectionCard({required this.collection, required this.urdu});
  final DuaCollection collection;
  final bool urdu;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gold = collection.group == 'ziyarat' || collection.group == 'amal';
    return PremiumCard(
      key: Key('collection-${collection.key}'),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      onTap: () => Get.toNamed(
        AppRoutes.duaList,
        arguments: {'collection': collection.key},
      ),
      child: Row(
        children: [
          IconBadge(
            DuaCollection.iconFor(collection.icon),
            color: gold ? AppColors.accent : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  collection.title(urdu),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (collection.subtitle(urdu).isNotEmpty)
                  Text(
                    collection.subtitle(urdu),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Pill('${collection.ids.length}'),
          Icon(
            Icons.chevron_right_rounded,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
