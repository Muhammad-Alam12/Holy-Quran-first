import 'package:quran_app/utils/l10n_helpers.dart';
import 'package:quran_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:quran_app/models/hijri_date.dart';
import 'package:quran_app/models/islamic_event.dart';
import 'package:quran_app/models/upcoming_event_item_model.dart';
import 'package:quran_app/providers/settings_provider.dart';
import 'package:quran_app/rescoures/appcolor.dart';
import 'package:quran_app/screens/calander.dart';

class UpcomingEventsSection extends StatelessWidget {
  const UpcomingEventsSection({super.key});

  UpcomingItem? _getNextEvent(HijriDate today) {
    // 1. Sort events chronologically by month and day
    final sortedEvents = List<IslamicEvent>.from(islamicEvents)
      ..sort((a, b) {
        if (a.month != b.month) return a.month.compareTo(b.month);
        return a.day.compareTo(b.day);
      });

    // 2. Find the first event that is today or in the future (within this year)
    for (var e in sortedEvents) {
      if (e.month > today.month || (e.month == today.month && e.day >= today.day)) {
        return UpcomingItem(
          event: e,
          hijri: HijriDate(year: today.year, month: e.month, day: e.day),
        );
      }
    }

    // 3. If no event left this year, return the first event of next year
    if (sortedEvents.isNotEmpty) {
      final e = sortedEvents.first;
      return UpcomingItem(
        event: e,
        hijri: HijriDate(year: today.year + 1, month: e.month, day: e.day),
      );
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final today = settings.getHijriDate(DateTime.now());
    final nextEvent = _getNextEvent(today);
    if (nextEvent == null) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context).nextEvent,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Appcolor.brown800,
                ),
              ),
              TextButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const JafariCalendarScreen())),
                child: Text(AppLocalizations.of(context).viewCalendar, style: TextStyle(color: Appcolor.brown800.withOpacity(0.6), fontSize: 13)),
              ),
            ],
          ),
          SizedBox(height: 8),
          InkWell(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const JafariCalendarScreen())),
            child: _EventItem(item: nextEvent),
          ),
        ],
      ),
    );
  }
}

class _EventItem extends StatelessWidget {
  final UpcomingItem item;
  const _EventItem({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Appcolor.appbarbg,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Appcolor.brown800.withOpacity(0.04),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Appcolor.brown800,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  item.hijri.day.toString(),
                  style: GoogleFonts.lato(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  item.hijri.monthName.substring(0, 3),
                  style: GoogleFonts.lato(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eventTitle(AppLocalizations.of(context), item.event),
                  style: GoogleFonts.lato(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Appcolor.brown800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  item.event.titleAr,
                  style: GoogleFonts.amiri(
                    fontSize: 14,
                    color: Appcolor.brown800.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: Appcolor.brown800.withOpacity(0.3), size: 24),
        ],
      ),
    );
  }
}
