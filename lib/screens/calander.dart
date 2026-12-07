import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quran_app/models/hijri_date.dart';
import 'package:quran_app/models/islamic_event.dart';
import 'package:quran_app/providers/settings_provider.dart';
import 'package:quran_app/rescoures/appcolor.dart';
import 'package:quran_app/widgets/calendar/calendar_header.dart';
import 'package:quran_app/widgets/calendar/calendar_grid.dart';
import 'package:quran_app/widgets/calendar/calendar_widgets.dart';

class JafariCalendarScreen extends StatefulWidget {
  const JafariCalendarScreen({super.key});
  @override
  State<JafariCalendarScreen> createState() => _JafariCalendarState();
}

class _JafariCalendarState extends State<JafariCalendarScreen> {
  static const int _centerPage = 5000;
  late final PageController _pageCtrl;
  late int _currentPage;
  HijriDate? _selectedDay;
  int _expandedIdx = -1;

  @override
  void initState() {
    super.initState();
    _currentPage = _centerPage;
    _pageCtrl    = PageController(initialPage: _centerPage);
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  HijriDate _monthAt(int page, HijriDate today) {
    final delta = page - _centerPage;
    return HijriDate(year: today.year, month: today.month, day: 1)
        .addMonths(delta);
  }

  void _prev() => _pageCtrl.previousPage(
      duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  void _next() => _pageCtrl.nextPage(
      duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  void _today() => _pageCtrl.animateToPage(
      _centerPage, duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final todayHijri = settings.getHijriDate(DateTime.now());
    final viewMonth = _monthAt(_currentPage, todayHijri);

    return Scaffold(
      backgroundColor: Appcolor.bg,
      body: Column(
        children: [
          CalendarHeader(
            viewMonth: viewMonth,
            onPrev: _prev,
            onNext: _next,
            onToday: _today,
            adjustment: settings.hijriAdjustment,
          ),
          const CalendarLegend(),
          const SizedBox(height: 8),
          Expanded(
            child: PageView.builder(
              controller: _pageCtrl,
              onPageChanged: (p) => setState(() {
                _currentPage = p;
                _selectedDay = null;
                _expandedIdx = -1;
              }),
              itemBuilder: (_, page) => SingleChildScrollView(
                child: Column(
                  children: [
                    CalendarGrid(
                      viewMonth: _monthAt(page, todayHijri),
                      selectedDay: _selectedDay,
                      onDayTap: (hd) => setState(() {
                        if (_selectedDay != null && hd.isSameDay(_selectedDay!)) {
                          _selectedDay = null;
                        } else {
                          _selectedDay = hd;
                        }
                        _expandedIdx = -1;
                      }),
                    ),
                    const SizedBox(height: 24),
                    if (_selectedDay != null)
                      DayPanel(
                        hd: _selectedDay!,
                        today: todayHijri,
                        events: islamicEvents.where((e) => e.month == _selectedDay!.month && e.day == _selectedDay!.day).toList(),
                        expandedIdx: _expandedIdx,
                        onExpand: (i) => setState(() => _expandedIdx = i),
                        onClose: () => setState(() {
                          _selectedDay = null;
                          _expandedIdx = -1;
                        }),
                      )
                    else
                      UpcomingEventsPanel(
                        viewMonth: _monthAt(page, todayHijri),
                        today: todayHijri,
                        expandedIdx: _expandedIdx,
                        onExpand: (i) => setState(() => _expandedIdx = i),
                      ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

