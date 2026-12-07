import 'package:intl/intl.dart';
import 'package:quran_app/utils/l10n_helpers.dart';
import 'package:quran_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:quran_app/ad_manager/controller_ads.dart';
import 'package:quran_app/models/hijri_date.dart';
import 'package:quran_app/rescoures/appcolor.dart';
import 'package:quran_app/rescoures/calendar_colors.dart';

class CalendarHeader extends StatelessWidget {
  final HijriDate viewMonth;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onToday;

  final int adjustment;
  const CalendarHeader({
    super.key,
    required this.viewMonth,
    required this.onPrev,
    required this.onNext,
    required this.onToday,
    this.adjustment = 0,
  });

  String _gregorianRange(HijriDate hm, String locale) {
    final first = HijriDate(year: hm.year, month: hm.month, day: 1).toGregorian(adjustment);
    final last  = HijriDate(year: hm.year, month: hm.month, day: hm.daysInThisMonth).toGregorian(adjustment);
    String mo(DateTime d) => DateFormat.MMM(locale).format(d);
    if (first.month == last.month) return '${mo(first)} ${first.year}';
    return '${mo(first)} – ${mo(last)} ${last.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Appcolor.appbarbg,
        boxShadow: [
          BoxShadow(
            color: calendarBrown600.withOpacity(0.1),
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
                  icon: const Icon(Icons.arrow_back_ios_new, color: calendarBrown800, size: 20),
                  onPressed: () {
                    Provider.of<InterAdController>(context, listen: false).onTapped();
                    Navigator.pop(context);
                  },
                ),
                Text(
                  AppLocalizations.of(context).jafariCalendar,
                  style: GoogleFonts.playfairDisplay(
                    color: calendarBrown800,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.calendar_today_outlined, color: calendarBrown800, size: 22),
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
                    color: Colors.black.withOpacity(0.04),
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
                          viewMonth.monthNameAr,
                          style: GoogleFonts.amiri(
                            color: calendarBrown800,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            height: 1.2,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        Text(
                          '${hijriMonthName(AppLocalizations.of(context), viewMonth.month)} ${AppLocalizations.of(context).yearAH(viewMonth.year)}',
                          style: GoogleFonts.lato(
                            color: calendarBrown800,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        Text(
                          _gregorianRange(viewMonth, Localizations.localeOf(context).toString()),
                          style: GoogleFonts.lato(
                            color: calendarBrown600.withOpacity(0.7),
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
            color: calendarBrown200.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: calendarBrown800, size: 24),
        ),
      );
}

