import 'package:quran_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';

class HijriCalendarCard extends StatelessWidget {
  const HijriCalendarCard({super.key});

  @override
  Widget build(BuildContext context) {
    var _today = HijriCalendar.now();
    // Adjust logic can be added here if user settings exist
    // _today.hDay += 1;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF0),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).primaryColor.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.brown.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).hijriDateTitle,
                style: GoogleFonts.lato(
                  color: Colors.brown[400],
                  fontSize: 12,
                  fontWeight: FontWeight.bold
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    "${_today.hDay}",
                    style: GoogleFonts.amiri(
                      color: Theme.of(context).primaryColor,
                      fontSize: 32,
                      fontWeight: FontWeight.bold
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _today.longMonthName,
                        style: GoogleFonts.amiri(
                          color: Colors.brown[800],
                          fontSize: 18,
                          fontWeight: FontWeight.bold
                        ),
                      ),
                      Text(
                        "${_today.hYear} AH",
                        style: GoogleFonts.lato(
                          color: Colors.brown[600],
                          fontSize: 14
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          Container(
             padding: const EdgeInsets.all(12),
             decoration: BoxDecoration(
               color: Theme.of(context).colorScheme.secondary.withOpacity(0.1),
               shape: BoxShape.circle,
             ),
             child: Icon(
               Icons.calendar_month_rounded,
               color: Theme.of(context).colorScheme.secondary,
               size: 32,
             ),
          ),
        ],
      ),
    );
  }
}
