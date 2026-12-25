import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../app/routes/app_routes.dart';
import '../../core/i18n/l10n.dart';
import '../../core/utils/arabic_utils.dart';
import '../../core/utils/hijri_utils.dart';
import '../../first/ad_manager/controller_ads.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/mihrab_kit.dart';
import '../duas/data/dua_models.dart';
import '../duas/presentation/controllers/duas_controller.dart';
import 'calendar.dart';
import 'jafari_calendar_controller.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/utils/script_text.dart';
import '../../core/widgets/app_backdrop.dart';
import 'hijri_adjust_control.dart';

// ─────────────────────────────────────────────────────────────
//  v1.5.1: the Jafari calendar in the "Mihrab & Manuscript" style
//  (espresso month arch, parchment grid, gold today / selection), drawn
//  from Tawalla's calendar logic and shia_events.json
//  (JafariCalendarController).
// ─────────────────────────────────────────────────────────────

/// FIRST's five visual kinds for Tawalla's event types.
String visualType(String tawallaType) => switch (tawallaType) {
  'eid' => 'eid',
  'martyrdom' => 'martyrdom',
  'birth' => 'birth',
  'night' => 'fast',
  _ => 'special',
};

Color typeColor(String t) {
  switch (t) {
    case 'eid':
      return AppColors.success;
    case 'martyrdom':
      return AppColors.danger;
    case 'birth':
      return AppColors.accent;
    case 'fast':
      return AppColors.info;
    case 'special':
      return AppColors.primary;
    default:
      return AppColors.mutedText;
  }
}

/// Soft tint of an event type for the card's icon well.
Color typeBg(String t) => typeColor(t).withValues(alpha: 0.12);

/// Event colour readable on the theme's card (the walnut "special" turns
/// gold on the dark theme).
Color typeInk(BuildContext c, String t) =>
    Rd.isDark(c) && t == 'special' ? AppColors.darkPrimary : typeColor(t);

IconData typeIcon(String t) {
  switch (t) {
    case 'eid':
      return Icons.celebration;
    case 'martyrdom':
      return Icons.water_drop;
    case 'birth':
      return Icons.star_rounded;
    case 'fast':
      return Icons.nightlight_round;
    default:
      return Icons.event;
  }
}

String hijriMonthLabel(int month) => HijriUtils.monthNames[month - 1].tr;
String yearAh(int year) => '@year AH'.trParams({'year': '$year'});

class JafariCalendarScreen extends StatefulWidget {
  const JafariCalendarScreen({super.key});

  @override
  State<JafariCalendarScreen> createState() => _JafariCalendarState();
}

class _JafariCalendarState extends State<JafariCalendarScreen> {
  late final JafariCalendarController c;
  late final PageController _pageCtrl;

  @override
  void initState() {
    super.initState();
    c = Get.put(JafariCalendarController());
    _pageCtrl = PageController(
      initialPage: JafariCalendarController.centerPage,
    );
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    Get.delete<JafariCalendarController>();
    super.dispose();
  }

  void _prev() => _pageCtrl.previousPage(
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeInOut,
  );
  void _next() => _pageCtrl.nextPage(
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeInOut,
  );
  void _today() => _pageCtrl.animateToPage(
    JafariCalendarController.centerPage,
    duration: const Duration(milliseconds: 350),
    curve: Curves.easeInOut,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Rd.bg(context),
      body: AppBackdrop(
        banner: true,
        child: SafeArea(
          bottom: false,
          child: Obx(() {
            c.settings.hijriAdjustment.value; // redraw on adjustment change
            final today = c.today;
            return Column(
              children: [
                CalendarTopBar(onToday: _today),
                Expanded(
                  child: PageView.builder(
                    controller: _pageCtrl,
                    onPageChanged: c.onPage,
                    itemBuilder: (_, page) => SingleChildScrollView(
                      padding: EdgeInsets.only(
                        bottom: Rd.scrollBottom(context),
                      ),
                      child: Obx(() {
                        final month = c.monthAt(page);
                        final sel = c.selected.value;
                        final exp = c.expanded.value;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            CalendarHeader(
                              c: c,
                              viewMonth: month,
                              onPrev: _prev,
                              onNext: _next,
                              onToday: _today,
                            ),
                            const CalendarLegend(),
                            CalendarGrid(
                              c: c,
                              viewMonth: month,
                              today: today,
                              selectedDay: sel,
                              onDayTap: c.tapDay,
                            ),
                            AmalEntryCard(month: month.month),
                            if (sel != null)
                              EventsPanel(
                                c: c,
                                month: sel,
                                events: c.on(sel.month, sel.day),
                                dayOf: (_) => sel.day,
                                emptyText: 'No events on this day'.tr,
                                expandedIdx: exp,
                              )
                            else
                              EventsPanel(
                                c: c,
                                month: month,
                                events: c.inMonth(month.month),
                                dayOf: (e) => e.day,
                                emptyText: 'No events this month'.tr,
                                expandedIdx: exp,
                              ),
                            const SizedBox(height: 24),
                          ],
                        );
                      }),
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

/// Back, title, the Hijri adjustment and Today.
class CalendarTopBar extends StatelessWidget {
  const CalendarTopBar({super.key, required this.onToday});
  final VoidCallback onToday;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(6, 6, 16, 4),
      child: Row(
        children: [
          IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: Icon(Icons.arrow_back_rounded, color: Rd.ink(context)),
            onPressed: () {
              if (Get.isRegistered<InterAdController>()) {
                Get.find<InterAdController>().onTapped();
              }
              Navigator.maybePop(context);
            },
          ),
          Expanded(
            // Shrinks to fit rather than cutting the title on 360 dp phones.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                'Jafari Islamic Calendar'.tr,
                maxLines: 1,
                style: Rd.display(context, size: 21),
              ),
            ),
          ),
          const SizedBox(width: 6),
          RdRoundButton(
            key: const Key('calendar-hijri-adjust'),
            icon: Icons.tune_rounded,
            tooltip: 'Hijri date adjustment (moon sighting)'.tr,
            onPressed: () => HijriAdjustControl.showSheet(context),
          ),
          const SizedBox(width: 8),
          RdRoundButton(
            key: const Key('calendar-today'),
            icon: Icons.today_rounded,
            tooltip: 'Today'.tr,
            onPressed: onToday,
          ),
        ],
      ),
    );
  }
}

/// The month in an espresso mihrab panel: Arabic month name in gold, the
/// month and year, its Gregorian span and the adjustment in use.
class CalendarHeader extends StatelessWidget {
  const CalendarHeader({
    super.key,
    required this.c,
    required this.viewMonth,
    required this.onPrev,
    required this.onNext,
    required this.onToday,
  });

  final JafariCalendarController c;
  final HDay viewMonth;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onToday;

  String _gregorianRange(String locale) {
    final first = c.toGregorian(viewMonth.year, viewMonth.month, 1);
    final last = c.toGregorian(
      viewMonth.year,
      viewMonth.month,
      c.daysIn(viewMonth.year, viewMonth.month),
    );
    String mo(DateTime d) => DateFormat.MMM(locale).format(d);
    if (first.month == last.month) return '${mo(first)} ${first.year}';
    return '${mo(first)} – ${mo(last)} ${last.year}';
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final dark = Rd.isDark(context);
    final adj = c.adjustment;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      child: Container(
        decoration: BoxDecoration(
          gradient: dark
              ? AppColors.headerGradientDark
              : AppColors.headerGradient,
          borderRadius: BorderRadius.circular(26),
          boxShadow: AppShadows.raised(context),
        ),
        child: Stack(
          children: [
            // Faint gold arch behind the month name.
            Positioned.fill(
              child: IgnorePointer(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(70, 10, 70, 0),
                  child: CustomPaint(
                    painter: MihrabOutlinePainter(
                      color: AppColors.accent.withValues(alpha: 0.35),
                      shoulder: 0.42,
                      stroke: 1.2,
                      inner: 6,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 22, 10, 14),
              child: Row(
                children: [
                  _navBtn(
                    context,
                    Icons.chevron_left_rounded,
                    'Previous month'.tr,
                    onPrev,
                  ),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          HijriUtils.arabicMonths[viewMonth.month - 1],
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: AppFonts.amiri(
                            color: AppColors.goldLight,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            height: 1.35,
                          ),
                        ),
                        Text(
                          '${hijriMonthLabel(viewMonth.month)} ${yearAh(viewMonth.year)}',
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Rd.display(
                            context,
                            size: 19,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _gregorianRange(locale),
                          textAlign: TextAlign.center,
                          style: Rd.body(
                            context,
                            size: 12.5,
                            color: AppColors.goldLight.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _navBtn(
                    context,
                    Icons.chevron_right_rounded,
                    'Next month'.tr,
                    onNext,
                  ),
                ],
              ),
            ),
            if (adj != 0)
              PositionedDirectional(
                top: 10,
                end: 12,
                child: _AdjustPill(adj: adj),
              ),
          ],
        ),
      ),
    );
  }

  Widget _navBtn(
    BuildContext context,
    IconData icon,
    String tip,
    VoidCallback onTap,
  ) => Tooltip(
    message: tip,
    child: Material(
      color: Colors.white.withValues(alpha: 0.08),
      shape: CircleBorder(
        side: BorderSide(color: AppColors.accent.withValues(alpha: 0.6)),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          // Months run forwards in reading order: mirrored in RTL.
          child: Directionality.of(context) == TextDirection.rtl
              ? Transform.flip(
                  flipX: true,
                  child: Icon(icon, color: AppColors.goldLight, size: 24),
                )
              : Icon(icon, color: AppColors.goldLight, size: 24),
        ),
      ),
    ),
  );
}

/// "−1 day" on the month panel; opens the adjustment sheet.
class _AdjustPill extends StatelessWidget {
  const _AdjustPill({required this.adj});
  final int adj;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.accent.withValues(alpha: 0.22),
      shape: const StadiumBorder(),
      child: InkWell(
        key: const Key('calendar-adjust-pill'),
        customBorder: const StadiumBorder(),
        onTap: () => HijriAdjustControl.showSheet(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          child: Text(
            hijriDaysLabel(adj),
            style: Rd.body(context, size: 11, color: AppColors.goldLight),
          ),
        ),
      ),
    );
  }
}

class CalendarLegend extends StatelessWidget {
  const CalendarLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 6,
        children: [
          _leg(context, 'Eid'.tr, 'eid'),
          _leg(context, 'Martyrdom'.tr, 'martyrdom'),
          _leg(context, 'Birth'.tr, 'birth'),
          _leg(context, 'Nights'.tr, 'fast'),
          _leg(context, 'Special'.tr, 'special'),
        ],
      ),
    );
  }

  Widget _leg(BuildContext context, String label, String t) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: typeInk(context, t),
          shape: BoxShape.circle,
        ),
      ),
      const SizedBox(width: 5),
      Text(
        label,
        maxLines: 1,
        style: Rd.body(context, size: 11.5, color: Rd.ink(context)),
      ),
    ],
  );
}

class CalendarGrid extends StatelessWidget {
  const CalendarGrid({
    super.key,
    required this.c,
    required this.viewMonth,
    required this.today,
    this.selectedDay,
    required this.onDayTap,
  });

  final JafariCalendarController c;
  final HDay viewMonth;
  final HDay today;
  final HDay? selectedDay;
  final ValueChanged<HDay> onDayTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: RdCard(
        padding: const EdgeInsets.fromLTRB(6, 12, 6, 10),
        child: Column(
          children: [
            const WeekHeader(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Container(height: 1, color: Rd.line(context)),
            ),
            _grid(context),
          ],
        ),
      ),
    );
  }

  Widget _grid(BuildContext context) {
    final first = c.toGregorian(viewMonth.year, viewMonth.month, 1);
    final startWeekday = first.weekday % 7; // 0 = Sunday
    final days = c.daysIn(viewMonth.year, viewMonth.month);
    final total = ((startWeekday + days) / 7).ceil() * 7;
    final dark = Rd.isDark(context);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 4,
        crossAxisSpacing: 2,
        childAspectRatio: 0.8,
      ),
      itemCount: total,
      itemBuilder: (context, index) {
        if (index < startWeekday) return const SizedBox.shrink();
        final dayNum = index - startWeekday + 1;
        if (dayNum > days) return const SizedBox.shrink();

        final date = HDay(viewMonth.year, viewMonth.month, dayNum);
        final greg = c.toGregorian(date.year, date.month, date.day);
        final isT = date.same(today);
        final isSel = selectedDay != null && date.same(selectedDay!);
        final isFri = greg.weekday == DateTime.friday;
        final events = c.on(date.month, date.day);
        final types = events.map((e) => visualType(e.type)).toSet();
        final dot = types.contains('martyrdom')
            ? 'martyrdom'
            : types.contains('eid')
            ? 'eid'
            : types.isEmpty
            ? null
            : types.first;

        final Color numColor = isT
            ? (dark ? AppColors.midnight : AppColors.goldLight)
            : isFri
            ? (dark ? AppColors.accent : AppColors.goldDeep)
            : Rd.ink(context);
        final Color subColor = isT
            ? (dark ? AppColors.midnight : AppColors.goldLight).withValues(
                alpha: 0.75,
              )
            : Rd.muted(context).withValues(alpha: 0.8);

        return Semantics(
          button: true,
          selected: isSel,
          child: GestureDetector(
            key: Key('hday-${date.month}-${date.day}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => onDayTap(date),
            child: CustomPaint(
              painter: isT || isSel
                  ? MihrabOutlinePainter(
                      color: isSel ? AppColors.accent : Colors.transparent,
                      fill: isT
                          ? (dark ? AppColors.darkPrimary : AppColors.secondary)
                          : AppColors.accent.withValues(alpha: 0.10),
                      shoulder: 0.32,
                      stroke: isSel ? 2 : 0.01,
                    )
                  : null,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$dayNum',
                        style: Rd.display(
                          context,
                          size: 18,
                          color: numColor,
                          weight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${greg.day}',
                        style: Rd.body(context, size: 10, color: subColor),
                      ),
                      const SizedBox(height: 3),
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: dot == null
                              ? Colors.transparent
                              : isT
                              ? AppColors.accent
                              : typeInk(context, dot),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class WeekHeader extends StatelessWidget {
  const WeekHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = Localizations.localeOf(context).toString();
    // 2023-01-01 was a Sunday: localized short weekday names in grid order.
    String dayLabel(int i) =>
        DateFormat.E(loc).format(DateTime(2023, 1, 1 + i));
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Text(
              dayLabel(i),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.clip,
              style: Rd.body(
                context,
                size: 12,
                color: i == 5 ? Rd.eyebrowColor(context) : Rd.muted(context),
              ).copyWith(fontWeight: FontWeight.w700),
            ),
          ),
      ],
    );
  }
}

/// A'mal of the month shown (Mafatih al-Jinan), from the calendar.
class AmalEntryCard extends StatelessWidget {
  const AmalEntryCard({super.key, required this.month});
  final int month;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 0),
      child: RdCard(
        key: const Key('calendar-amal'),
        color: Rd.tint(context),
        padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
        onTap: () => Get.toNamed(AppRoutes.amalMonth, arguments: month),
        child: Row(
          children: [
            const RdIconWell(Icons.auto_stories_rounded, size: 42),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Rd.caps('Mafatih al-Jinan'.tr),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Rd.eyebrow(context),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'A\'maal of @month'.trParams({
                      'month': hijriMonthLabel(month),
                    }),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Rd.display(context, size: 17),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: Rd.muted(context),
              textDirection: Directionality.of(context),
            ),
          ],
        ),
      ),
    );
  }
}

/// The events list under the grid: a selected day's events, or the month's.
class EventsPanel extends StatelessWidget {
  const EventsPanel({
    super.key,
    required this.c,
    required this.month,
    required this.events,
    required this.dayOf,
    required this.emptyText,
    required this.expandedIdx,
  });

  final JafariCalendarController c;
  final HDay month;
  final List<ShiaEvent> events;
  final int Function(ShiaEvent) dayOf;
  final String emptyText;
  final int expandedIdx;

  @override
  Widget build(BuildContext context) {
    final count = events.length == 1
        ? '1 event'.tr
        : '@n events'.trParams({'n': '${events.length}'});
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 22, 16, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '@month @year AH  —  Events'.trParams({
                    'month': hijriMonthLabel(month.month),
                    'year': '${month.year}',
                  }),
                  style: Rd.display(context, size: 19),
                ),
              ),
              if (events.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: ShapeDecoration(
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: AppColors.accent.withValues(alpha: 0.55),
                      ),
                    ),
                  ),
                  child: Text(
                    count,
                    style: Rd.body(
                      context,
                      size: 11.5,
                      color: Rd.ink(context),
                    ).copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
        ),
        if (events.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: RdCard(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Icon(Icons.event_busy_rounded, color: Rd.muted(context)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(emptyText, style: Rd.body(context, size: 13)),
                  ),
                ],
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: events.length,
            itemBuilder: (context, index) {
              final e = events[index];
              return EventCard(
                event: e,
                year: month.year,
                day: dayOf(e),
                isExpanded: expandedIdx == index,
                onTap: () => c.toggle(index),
              );
            },
          ),
      ],
    );
  }
}

class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    required this.year,
    required this.day,
    required this.isExpanded,
    required this.onTap,
  });

  final ShiaEvent event;
  final int year;
  final int day;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = visualType(event.type);
    final color = typeInk(context, t);
    final icon = typeIcon(t);
    final detail = Rd.body(
      context,
      size: 13,
    ).copyWith(height: 1.5, color: Rd.ink(context).withValues(alpha: 0.85));
    final masumName = L10n.maybe(DuaMeta.masumNames[event.masum]);
    final lib = Get.isRegistered<DuasController>()
        ? Get.find<DuasController>()
        : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: RdCard(
        padding: EdgeInsets.zero,
        onTap: onTap,
        child: Stack(
          children: [
            // Event-type stripe on the reading-start edge.
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: 4,
              child: ColoredBox(color: color),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      12,
                      14,
                      8,
                      14,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.13),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(icon, color: color, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                Rd.caps(
                                  '$day ${hijriMonthLabel(event.month)} ${yearAh(year)}',
                                ),
                                style: Rd.eyebrow(context, color: color),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                event.title,
                                style: Rd.title(context, size: 15),
                              ),
                              // The Hijri date in Arabic.
                              Text(
                                '${ArabicUtils.toArabicDigits(day)} ${HijriUtils.arabicMonths[event.month - 1]}',
                                style: AppFonts.amiri(
                                  color: Rd.eyebrowColor(context),
                                  fontSize: 16,
                                ),
                                textDirection: TextDirection.rtl,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          isExpanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          color: Rd.muted(context),
                        ),
                      ],
                    ),
                  ),
                  if (isExpanded)
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        14,
                        0,
                        14,
                        16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 1,
                            margin: const EdgeInsets.only(bottom: 10),
                            color: Rd.line(context),
                          ),
                          if (masumName != null)
                            Text(
                              masumName,
                              style: detail.copyWith(
                                color: color,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          if (event.explanation != null)
                            MixedScriptText(
                              event.explanationText!,
                              base: L10n.isUrdu
                                  ? ScriptKind.urdu
                                  : ScriptKind.other,
                              style: detail,
                            ),
                          if (event.recommended.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              Rd.caps('Recommended'.tr),
                              style: Rd.eyebrow(context),
                            ),
                            const SizedBox(height: 4),
                            for (var k = 0; k < event.recommended.length; k++)
                              Builder(
                                builder: (_) {
                                  final id = k < event.recommendedIds.length
                                      ? event.recommendedIds[k]
                                      : null;
                                  final match = id == null
                                      ? null
                                      : lib?.byId(id);
                                  return InkWell(
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: match == null
                                        ? null
                                        : () => Get.toNamed(
                                            AppRoutes.duaReader,
                                            arguments: {'id': match.id},
                                          ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 3,
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Icon(
                                            match == null
                                                ? Icons.circle
                                                : Icons.menu_book_rounded,
                                            size: match == null ? 6 : 16,
                                            color: AppColors.accent,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              match?.title ??
                                                  L10n.data(
                                                    event.recommended[k],
                                                  ),
                                              style: detail.copyWith(
                                                color: match == null
                                                    ? null
                                                    : Rd.eyebrowColor(context),
                                                fontWeight: match == null
                                                    ? null
                                                    : FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                          ],
                          if (event.disputed != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Note on dates: @note'.trParams({
                                'note': event.disputedText!,
                              }),
                              style: detail.copyWith(
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          Text(
                            'Source: @src'.trParams({
                              'src': event.detailSource ?? event.source ?? '-',
                            }),
                            style: Rd.body(context, size: 11),
                          ),
                          Text(
                            'Dates are calculated (Umm al-Qura). The actual date depends on local moon sighting; follow your marja and local centre.'
                                .tr,
                            style: Rd.body(context, size: 11),
                          ),
                        ],
                      ),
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
