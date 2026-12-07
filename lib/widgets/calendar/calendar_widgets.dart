import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:quran_app/models/hijri_date.dart';
import 'package:quran_app/models/islamic_event.dart';
import 'package:quran_app/providers/settings_provider.dart';
import 'package:quran_app/models/upcoming_event_item_model.dart';
import 'package:quran_app/rescoures/appcolor.dart';
import 'package:quran_app/rescoures/calendar_colors.dart';

// ─────────────────────────────────────────────────────────────
//  Shared Helpers
// ─────────────────────────────────────────────────────────────

Color typeColor(String t) {
  switch (t) {
    case 'eid':       return const Color(0xFF2E7D32); // Dark Green
    case 'martyrdom': return const Color(0xFFC62828); // Dark Red
    case 'birth':     return const Color(0xFFF9A825); // Dark Gold
    case 'fast':      return const Color(0xFF1565C0); // Dark Blue
    case 'special':   return const Color(0xFF4E342E); // Dark Brown
    default:          return const Color(0xFF616161);
  }
}

Color typeBg(String t) {
  switch (t) {
    case 'eid':       return const Color(0xFFE8F5E9); // Light Green
    case 'martyrdom': return const Color(0xFFFFEBEE); // Light Red
    case 'birth':     return const Color(0xFFFFF8E1); // Light Gold
    case 'fast':      return const Color(0xFFE3F2FD); // Light Blue
    case 'special':   return const Color(0xFFF3EFE9); // Light Brown
    default:          return const Color(0xFFF5F5F5);
  }
}

IconData typeIcon(String t) {
  switch (t) {
    case 'eid':       return Icons.celebration;
    case 'martyrdom': return Icons.water_drop;
    case 'birth':     return Icons.star_rounded;
    case 'fast':      return Icons.nightlight_round;
    default:          return Icons.event;
  }
}

String typeLabel(String t) => t[0].toUpperCase() + t.substring(1);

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
          _leg('Eid', const Color(0xFF2E7D32)),
          _leg('Martyrdom', const Color(0xFFC62828)),
          _leg('Birth', const Color(0xFFF9A825)),
          _leg('Fasting', const Color(0xFF1565C0)),
          _leg('Special', const Color(0xFF4E342E)),
        ],
      ),
    );
  }

  Widget _leg(String label, Color c) => Row(children: [
    Container(width: 8, height: 8, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
    const SizedBox(width: 4),
    Text(label, style: GoogleFonts.lato(color: calendarBrown800, fontSize: 11, fontWeight: FontWeight.bold)),
  ]);
}

class DayPanel extends StatelessWidget {
  final HijriDate hd;
  final HijriDate today;
  final List<IslamicEvent> events;
  final int expandedIdx;
  final Function(int) onExpand;
  final VoidCallback onClose;

  const DayPanel({
    super.key,
    required this.hd,
    required this.today,
    required this.events,
    required this.expandedIdx,
    required this.onExpand,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final adj = Provider.of<SettingsProvider>(context, listen: false).hijriAdjustment;
    final greg = hd.toGregorian(adj);
    final monthName = HijriDate.monthNames[hd.month - 1];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              const Icon(Icons.calendar_today_outlined, color: calendarBrown800, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$monthName ${hd.year} AH  —  Events',
                  style: GoogleFonts.playfairDisplay(
                    color: calendarBrown800,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (events.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: calendarBrown200.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${events.length} event${events.length > 1 ? 's' : ''}',
                    style: GoogleFonts.lato(color: calendarBrown800, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
        ),
        if (events.isEmpty)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'No events on this day',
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
              return _EventCard(
                event: events[index],
                hijri: hd,
                isExpanded: expandedIdx == index,
                onTap: () => onExpand(index),
              );
            },
          ),
      ],
    );
  }
}

class UpcomingEventsPanel extends StatelessWidget {
  final HijriDate viewMonth;
  final HijriDate today;
  final int expandedIdx;
  final Function(int) onExpand;

  const UpcomingEventsPanel({
    super.key,
    required this.viewMonth,
    required this.today,
    required this.expandedIdx,
    required this.onExpand,
  });

  @override
  Widget build(BuildContext context) {
    final monthEvents = islamicEvents.where((e) => e.month == viewMonth.month).toList()
      ..sort((a, b) => a.day.compareTo(b.day));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              const Icon(Icons.calendar_today_outlined, color: calendarBrown800, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${viewMonth.monthName} ${viewMonth.year} AH  —  Events',
                  style: GoogleFonts.playfairDisplay(
                    color: calendarBrown800,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (monthEvents.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: calendarBrown200.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${monthEvents.length} event${monthEvents.length > 1 ? 's' : ''}',
                    style: GoogleFonts.lato(color: calendarBrown800, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
        ),
        if (monthEvents.isEmpty)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'No events this month',
              style: GoogleFonts.lato(color: calendarBrown600, fontSize: 14),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: monthEvents.length,
            itemBuilder: (context, index) {
              final e = monthEvents[index];
              return _EventCard(
                event: e,
                hijri: HijriDate(year: viewMonth.year, month: viewMonth.month, day: e.day),
                isExpanded: expandedIdx == index,
                onTap: () => onExpand(index),
              );
            },
          ),
      ],
    );
  }
}

class _EventCard extends StatelessWidget {
  final IslamicEvent event;
  final HijriDate hijri;
  final bool isExpanded;
  final VoidCallback onTap;

  const _EventCard({
    required this.event,
    required this.hijri,
    required this.isExpanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = typeColor(event.type);
    final bg = typeBg(event.type);
    final icon = typeIcon(event.type);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.1)),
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
                      color: color.withOpacity(0.15),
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
                          '${hijri.day} ${hijri.monthName} ${hijri.year} AH',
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
                        Text(
                          event.titleAr,
                          style: GoogleFonts.amiri(
                            color: color,
                            fontSize: 16,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: color.withOpacity(0.5),
                  ),
                ],
              ),
            ),
            if (isExpanded)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Text(
                  eventDescription(event),
                  style: GoogleFonts.lato(
                    color: calendarBrown600,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String eventDescription(IslamicEvent e) {
  switch ('${e.month}_${e.day}') {
    case '1_1':   return 'The first day of the Islamic lunar year marks the beginning of Muharram, the sacred month of mourning and remembrance.';
    case '1_10':  return 'The Day of Ashura. The beloved grandson of the Prophet, Imam Husayn ibn Ali (AS), was martyred in Karbala for truth and justice.';
    case '3_17':  return 'The birth anniversary of the Holy Prophet Muhammad (PBUH) and Imam Jafar al-Sadiq (AS).';
    case '10_1':  return 'Eid al-Fitr is the festival of breaking the fast after the blessed month of Ramadan.';
    case '12_10': return 'Eid al-Adha commemorates Prophet Ibrahim\'s willingness to sacrifice his son Ismail as an act of obedience to Allah.';
    case '12_18': return 'Eid al-Ghadir celebrates the declaration of Imam Ali (AS) as the successor of Prophet Muhammad (PBUH).';
    default:
      if (e.type == 'martyrdom') return 'A day of mourning and remembrance for one of the holy personalities of Ahlul Bayt (AS).';
      if (e.type == 'birth')     return 'A day of celebration marking the blessed birth of one of the holy personalities of the Prophet\'s household (AS).';
      if (e.type == 'eid')       return 'A blessed celebration in the Islamic calendar observed with prayer and gratitude.';
      return 'A special occasion in the Islamic calendar observed with prayer and remembrance.';
  }
}

