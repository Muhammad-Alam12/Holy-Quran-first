import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quran_app/providers/settings_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quran_app/models/hijri_date.dart';
import 'package:quran_app/models/islamic_event.dart';
import 'package:quran_app/rescoures/appcolor.dart';
import 'package:quran_app/rescoures/calendar_colors.dart';
import 'package:quran_app/widgets/calendar/calendar_widgets.dart';

class CalendarGrid extends StatelessWidget {
  final HijriDate viewMonth;
  final HijriDate? selectedDay;
  final Function(HijriDate) onDayTap;

  const CalendarGrid({
    super.key,
    required this.viewMonth,
    this.selectedDay,
    required this.onDayTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const WeekHeader(),
        const SizedBox(height: 8),
        _buildGrid(context),
      ],
    );
  }

  Widget _buildGrid(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    final adj = settings.hijriAdjustment;

    final first = HijriDate(year: viewMonth.year, month: viewMonth.month, day: 1);
    final startWeekday = first.toGregorian(adj).weekday % 7; // 0=Sun
    final days = viewMonth.daysInThisMonth;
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

        final date = HijriDate(year: viewMonth.year, month: viewMonth.month, day: dayNum);
        final greg = date.toGregorian(adj);
        final settings = context.watch<SettingsProvider>();
        final now = settings.getHijriDate(DateTime.now());
        
        final isT = date.year == now.year && date.month == now.month && date.day == now.day;
        final isSel = selectedDay != null && date.year == selectedDay!.year && date.month == selectedDay!.month && date.day == selectedDay!.day;
        final isFri = greg.weekday == DateTime.friday;
        
        final events = islamicEvents.where((e) => e.month == date.month && e.day == date.day).toList();
        final hasEvt = events.isNotEmpty;

        Color? bgColor;
        if (isT) bgColor = calendarRed100.withOpacity(0.5);
        if (isSel) bgColor = Colors.transparent; // Border will handle it

        return GestureDetector(
          onTap: () => onDayTap(date),
          child: Container(
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
              border: isSel ? Border.all(color: calendarGoldAccent, width: 2) : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('$dayNum',
                  style: GoogleFonts.lato(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isFri ? calendarGoldAccent : calendarBrown800,
                  ),
                ),
                Text('${greg.day}',
                  style: GoogleFonts.lato(
                    fontSize: 10,
                    color: calendarBrown600.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 2),
                if (hasEvt)
                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: events.any((e) => e.type == 'martyrdom') ? calendarRed700 : (events.any((e) => e.type == 'eid') ? calendarGreen700 : calendarGoldAccent),
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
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
    const days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final loc = Localizations.localeOf(context).toString();
    // 2023-01-01 was a Sunday: localized short weekday names in grid order.
    String dayLabel(String d) => DateFormat.E(loc).format(DateTime(2023, 1, 1 + days.indexOf(d)));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: days.map((d) => Expanded(
          child: Text(dayLabel(d),
            textAlign: TextAlign.center,
            style: GoogleFonts.lato(
              color: d == 'Fri' ? calendarGoldAccent : calendarBrown600.withOpacity(0.6),
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        )).toList(),
      ),
    );
  }
}



