import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../app/routes/app_routes.dart';
import '../../core/i18n/l10n.dart';
import '../../core/utils/arabic_utils.dart';
import '../../core/utils/hijri_utils.dart';
import '../../first/ad_manager/controller_ads.dart';
import '../../first/rescoures/appcolor.dart';
import '../../first/rescoures/calendar_colors.dart';
import '../duas/data/dua_models.dart';
import '../duas/presentation/controllers/duas_controller.dart';
import 'calendar.dart';
import 'jafari_calendar_controller.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/utils/script_text.dart';
import '../../core/widgets/app_backdrop.dart';

// ─────────────────────────────────────────────────────────────
//  FIRST's Jafari calendar look (v1.0.4 / v1.1.0), drawn from Tawalla's
//  calendar logic and shia_events.json (JafariCalendarController).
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
      return const Color(0xFF2E7D32);
    case 'martyrdom':
      return const Color(0xFFC62828);
    case 'birth':
      return const Color(0xFFF9A825);
    case 'fast':
      return const Color(0xFF1565C0);
    case 'special':
      return const Color(0xFF4E342E);
    default:
      return const Color(0xFF616161);
  }
}

Color typeBg(String t) {
  switch (t) {
    case 'eid':
      return const Color(0xFFE8F5E9);
    case 'martyrdom':
      return const Color(0xFFFFEBEE);
    case 'birth':
      return const Color(0xFFFFF8E1);
    case 'fast':
      return const Color(0xFFE3F2FD);
    case 'special':
      return const Color(0xFFF3EFE9);
    default:
      return const Color(0xFFF5F5F5);
  }
}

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
      backgroundColor: Appcolor.bg,
      body: AppBackdrop(banner: true, child: Obx(() {
        c.settings.hijriAdjustment.value; // redraw on adjustment change
        final viewMonth = c.monthAt(c.page.value);
        final today = c.today;
        return Column(
          children: [
            CalendarHeader(
              c: c,
              viewMonth: viewMonth,
              onPrev: _prev,
              onNext: _next,
              onToday: _today,
            ),
            const CalendarLegend(),
            const SizedBox(height: 8),
            Expanded(
              child: PageView.builder(
                controller: _pageCtrl,
                onPageChanged: c.onPage,
                itemBuilder: (_, page) => SingleChildScrollView(
                  child: Obx(() {
                    final month = c.monthAt(page);
                    final sel = c.selected.value;
                    final exp = c.expanded.value;
                    return Column(
                      children: [
                        CalendarGrid(
                          c: c,
                          viewMonth: month,
                          today: today,
                          selectedDay: sel,
                          onDayTap: c.tapDay,
                        ),
                        const SizedBox(height: 24),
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
                        const SizedBox(height: 40),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        );
      }),),
    );
  }
}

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
    return Container(
      decoration: BoxDecoration(
        color: Appcolor.appbarbg,
        boxShadow: [
          BoxShadow(
            color: calendarBrown600.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: calendarBrown800,
                    size: 20,
                  ),
                  onPressed: () {
                    if (Get.isRegistered<InterAdController>()) {
                      Get.find<InterAdController>().onTapped();
                    }
                    Navigator.maybePop(context);
                  },
                ),
                Flexible(
                  child: Text(
                    'Jafari Islamic Calendar'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.playfairDisplay(
                      color: calendarBrown800,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Today'.tr,
                  icon: const Icon(
                    Icons.calendar_today_outlined,
                    color: calendarBrown800,
                    size: 22,
                  ),
                  onPressed: onToday,
                ),
              ],
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Appcolor.bg,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  _navBtn(Icons.chevron_left, onPrev),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          HijriUtils.arabicMonths[viewMonth.month - 1],
                          style: AppFonts.amiri(
                            color: calendarBrown800,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            height: 1.2,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        Text(
                          '${hijriMonthLabel(viewMonth.month)} ${yearAh(viewMonth.year)}',
                          style: GoogleFonts.lato(
                            color: calendarBrown800,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        Text(
                          _gregorianRange(locale),
                          style: GoogleFonts.lato(
                            color: calendarBrown600.withValues(alpha: 0.7),
                            fontSize: 13,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  _navBtn(Icons.chevron_right, onNext),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navBtn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: calendarBrown200.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: calendarBrown800, size: 24),
    ),
  );
}

class CalendarLegend extends StatelessWidget {
  const CalendarLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Appcolor.bg,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _leg('Eid'.tr, const Color(0xFF2E7D32)),
          _leg('Martyrdom'.tr, const Color(0xFFC62828)),
          _leg('Birth'.tr, const Color(0xFFF9A825)),
          _leg('Nights'.tr, const Color(0xFF1565C0)),
          _leg('Special'.tr, const Color(0xFF4E342E)),
        ],
      ),
    );
  }

  Widget _leg(String label, Color c) => Flexible(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.lato(
              color: calendarBrown800,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    ),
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
    return Column(
      children: [const WeekHeader(), const SizedBox(height: 8), _grid()],
    );
  }

  Widget _grid() {
    final first = c.toGregorian(viewMonth.year, viewMonth.month, 1);
    final startWeekday = first.weekday % 7; // 0 = Sunday
    final days = c.daysIn(viewMonth.year, viewMonth.month);
    final total = ((startWeekday + days) / 7).ceil() * 7;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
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

        Color? bgColor;
        if (isT) bgColor = calendarRed100.withValues(alpha: 0.5);
        if (isSel) bgColor = Colors.transparent;

        return GestureDetector(
          key: Key('hday-${date.month}-${date.day}'),
          onTap: () => onDayTap(date),
          child: Container(
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
              border: isSel
                  ? Border.all(color: calendarGoldAccent, width: 2)
                  : null,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$dayNum',
                    style: GoogleFonts.lato(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isFri ? calendarGoldAccent : calendarBrown800,
                    ),
                  ),
                  Text(
                    '${greg.day}',
                    style: GoogleFonts.lato(
                      fontSize: 10,
                      color: calendarBrown600.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 2),
                  if (events.isNotEmpty)
                    Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: types.contains('martyrdom')
                            ? calendarRed700
                            : (types.contains('eid')
                                  ? calendarGreen700
                                  : calendarGoldAccent),
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: Text(
                dayLabel(i),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.clip,
                style: GoogleFonts.lato(
                  color: i == 5
                      ? calendarGoldAccent
                      : calendarBrown600.withValues(alpha: 0.6),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
        ],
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
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                color: calendarBrown800,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '@month @year AH  —  Events'.trParams({
                    'month': hijriMonthLabel(month.month),
                    'year': '${month.year}',
                  }),
                  style: GoogleFonts.playfairDisplay(
                    color: calendarBrown800,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (events.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: calendarBrown200.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    count,
                    style: GoogleFonts.lato(
                      color: calendarBrown800,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (events.isEmpty)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              emptyText,
              style: GoogleFonts.lato(color: calendarBrown600, fontSize: 14),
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
    final color = typeColor(t);
    final bg = typeBg(t);
    final icon = typeIcon(t);
    final detail = GoogleFonts.lato(
      color: calendarBrown600,
      fontSize: 13,
      height: 1.5,
    );
    final masumName = L10n.maybe(DuaMeta.masumNames[event.masum]);
    final lib = Get.isRegistered<DuasController>()
        ? Get.find<DuasController>()
        : null;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.1)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: color, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$day ${hijriMonthLabel(event.month)} ${yearAh(year)}',
                          style: GoogleFonts.lato(
                            color: color,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          event.title,
                          style: GoogleFonts.lato(
                            color: calendarBrown800,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        // FIRST's Arabic line, now the Hijri date in Arabic.
                        Text(
                          '${ArabicUtils.toArabicDigits(day)} ${HijriUtils.arabicMonths[event.month - 1]}',
                          style: AppFonts.amiri(color: color, fontSize: 16),
                          textDirection: TextDirection.rtl,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: color.withValues(alpha: 0.5),
                  ),
                ],
              ),
            ),
            if (isExpanded)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                        base: L10n.isUrdu ? ScriptKind.urdu : ScriptKind.other,
                        style: detail,
                      ),
                    if (event.recommended.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Recommended'.tr,
                        style: detail.copyWith(fontWeight: FontWeight.bold),
                      ),
                      for (var k = 0; k < event.recommended.length; k++)
                        Builder(
                          builder: (_) {
                            final id = k < event.recommendedIds.length
                                ? event.recommendedIds[k]
                                : null;
                            final match = id == null ? null : lib?.byId(id);
                            return InkWell(
                              onTap: match == null
                                  ? null
                                  : () => Get.toNamed(
                                      AppRoutes.duaReader,
                                      arguments: {'id': match.id},
                                    ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 2,
                                ),
                                child: Text(
                                  '• ${match?.title ?? L10n.data(event.recommended[k])}',
                                  style: detail.copyWith(
                                    color: match == null ? null : color,
                                    decoration: match == null
                                        ? null
                                        : TextDecoration.underline,
                                  ),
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
                        style: detail.copyWith(fontStyle: FontStyle.italic),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      'Source: @src'.trParams({
                        'src': event.detailSource ?? event.source ?? '-',
                      }),
                      style: detail.copyWith(fontSize: 11),
                    ),
                    Text(
                      'Dates are calculated (Umm al-Qura). The actual date depends on local moon sighting; follow your marja and local centre.'
                          .tr,
                      style: detail.copyWith(fontSize: 11),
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
