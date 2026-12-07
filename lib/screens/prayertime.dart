import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:quran_app/models/hijri_date.dart';
import 'package:quran_app/models/prayer_time_model.dart';
import 'package:quran_app/providers/settings_provider.dart';
import 'package:quran_app/providers/manual_alarm_provider.dart';
import 'package:quran_app/providers/jafari_prayer_time_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math' as math;
import 'package:quran_app/rescoures/appcolor.dart';
import 'package:quran_app/ad_manager/controller_ads.dart';
import 'package:quran_app/l10n/app_localizations.dart';
import 'package:quran_app/utils/l10n_helpers.dart';
import 'package:quran_app/widgets/location_picker_sheet.dart';
import 'package:quran_app/widgets/prayer_settings_sheet.dart';

// ─────────────────────────────────────────────────────────────
//  Colors & Styles
// ─────────────────────────────────────────────────────────────

// ─────────────────────────────────────────────────────────────
//  Colors & Styles
// ─────────────────────────────────────────────────────────────
const Color _bgColorTop = Color(0xFFD4C4A8);
const Color _bgColorList = Color(0xFFFDF6E3);
const Color _cardColor = Color(0xFFFFF9EE);
const Color _brownDark = Color(0xFF4E342E);
const Color _brownMedium = Color(0xFF6D4C41);
const Color _gold = Color(0xFFC8973A);

// ─────────────────────────────────────────────────────────────
//  Prayer Times Screen
// ─────────────────────────────────────────────────────────────
class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key});
  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  static const int _todayIndex = 10000;
  late final ScrollController _scrollCtrl;
  late DateTime _today;
  late DateTime _selectedDate;
  int _selectedIndex = _todayIndex;

  @override
  void initState() {
    super.initState();
    _today = DateTime.now();
    _selectedDate = _dateOf(_todayIndex);
    _scrollCtrl = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollTo(_todayIndex, animate: false);
    });
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  DateTime _dateOf(int index) {
    final base = DateTime(_today.year, _today.month, _today.day);
    return base.add(Duration(days: index - _todayIndex));
  }

  void _scrollTo(int index, {bool animate = true}) {
    if (!_scrollCtrl.hasClients) return;
    final screenW = MediaQuery.of(context).size.width;
    final offset = index * 58.0 - (screenW / 2 - 29.0);
    if (animate) {
      _scrollCtrl.animateTo(
        offset.clamp(0.0, _scrollCtrl.position.maxScrollExtent),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _scrollCtrl.jumpTo(offset.clamp(0.0, double.infinity));
    }
  }

  void _select(int index) {
    setState(() {
      _selectedIndex = index;
      _selectedDate = _dateOf(index);
    });
    _scrollTo(index);
  }

  bool _isToday(DateTime d) =>
      d.year == _today.year && d.month == _today.month && d.day == _today.day;

  String _shortDay(DateTime d) =>
      DateFormat.E(Localizations.localeOf(context).toString()).format(d);

  @override
  Widget build(BuildContext context) {
    return Consumer<PrayerTimesProvider>(
      builder: (context, provider, child) {
        final settings = context.watch<SettingsProvider>();
        final times = provider.getTimesForDate(_selectedDate);
        final hijri = settings.getHijriDate(_selectedDate);

        return Scaffold(
          backgroundColor: _bgColorTop,
          body: provider.isLoading && provider.prayers.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: _brownDark),
                    const SizedBox(height: 16),
                    Text(AppLocalizations.of(context).detectingLocation, style: TextStyle(color: _brownMedium)),
                  ],
                ),
              )
            : (provider.errorMessage != null || !provider.hasLocation) && provider.prayers.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.location_off_outlined, color: Colors.redAccent, size: 48),
                          const SizedBox(height: 16),
                          Text(
                            locationIssueText(AppLocalizations.of(context), provider.locationIssue) ??
                                provider.errorMessage ??
                                AppLocalizations.of(context).locationNotSetBody,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.lato(color: _brownDark),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: () => provider.useCurrentLocation(),
                            style: ElevatedButton.styleFrom(backgroundColor: _gold),
                            child: Text(AppLocalizations.of(context).useMyLocation),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () => showLocationPicker(context),
                            child: Text(AppLocalizations.of(context).chooseCity, style: GoogleFonts.lato(color: _brownDark)),
                          ),
                        ],
                      ),
                    ),
                  )
                : Column(
                    children: [
                      _buildAppBar(),
                      _buildTopCard(hijri),
                      _buildLocationRow(provider.locationLabel, provider),
                      _buildDateStrip(),
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            color: _bgColorList,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(30),
                              topRight: Radius.circular(30),
                            ),
                          ),
                          child: _buildPrayerList(provider, times),
                        ),
                      ),
                    ],
                  ),
        );
      },
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.only(top: 50, left: 16, right: 16, bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios_new, color: _brownDark, size: 22),
          ),
          Text(
            AppLocalizations.of(context).prayerTimes,
            style: GoogleFonts.playfairDisplay(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: _brownDark,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: AppLocalizations.of(context).prayerSettings,
                onPressed: () => showPrayerSettingsSheet(context),
                icon: const Icon(Icons.tune, color: _brownDark, size: 22),
              ),
              IconButton(
                tooltip: AppLocalizations.of(context).location,
                onPressed: () => showLocationPicker(context),
                icon: const Icon(Icons.my_location, color: _brownDark, size: 22),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTopCard(HijriDate hijri) {
    final today = _isToday(_selectedDate);
    final monthName = DateFormat.MMMM(Localizations.localeOf(context).toString()).format(_selectedDate);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 280;
          return Row(
            children: [
              // Gregorian
              Expanded(
                flex: 5,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: _bgColorTop.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.calendar_month_outlined, color: _brownDark, size: 20),
                    ),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              DateFormat('EEEE', Localizations.localeOf(context).toString()).format(_selectedDate),
                              style: GoogleFonts.lato(color: _gold, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${_selectedDate.day} $monthName',
                              style: GoogleFonts.lato(color: _brownDark, fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                          ),
                          Text(
                            '${_selectedDate.year}',
                            style: GoogleFonts.lato(color: _brownDark.withOpacity(0.6), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Container(height: 40, width: 1, color: _brownMedium.withOpacity(0.15)),
              ),
              // Hijri
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        AppLocalizations.of(context).hijriDate,
                        style: GoogleFonts.lato(color: _brownMedium.withOpacity(0.6), fontSize: 10),
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '${hijri.day} ${hijriMonthName(AppLocalizations.of(context), hijri.month)}',
                        textAlign: TextAlign.right,
                        style: GoogleFonts.lato(color: _brownDark, fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Text(
                      AppLocalizations.of(context).yearAH(hijri.year),
                      style: GoogleFonts.lato(color: _brownMedium.withOpacity(0.6), fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          );
        }
      ),
    );
  }

  Widget _buildLocationRow(String location, PrayerTimesProvider provider) {
    final l = AppLocalizations.of(context);
    return GestureDetector(
      onTap: () => showLocationPicker(context),
      child: Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: _brownDark.withOpacity(0.05),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.location_on, color: _brownMedium, size: 14),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  '$location  ·  ${provider.method == PrayerCalcMethod.tehran ? l.methodTehran : l.jafariFiqh}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.lato(color: _brownMedium, fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }

  Widget _buildDateStrip() {
    return SizedBox(
      height: 85,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ListView.builder(
            controller: _scrollCtrl,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 50),
            itemCount: 20001,
            itemExtent: 58.0,
            itemBuilder: (context, index) {
              final date = _dateOf(index);
              final isSel = index == _selectedIndex;
              return GestureDetector(
                onTap: () => _select(index),
                child: Container(
                  width: 58,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    children: [
                      Text(
                        _shortDay(date),
                        style: GoogleFonts.lato(
                          color: isSel ? _brownDark : _brownMedium.withOpacity(0.4),
                          fontSize: 11,
                          fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 42,
                        height: 44,
                        decoration: BoxDecoration(
                          color: isSel ? _brownDark : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: isSel ? null : Border.all(color: _brownDark.withOpacity(0.1)),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${date.day}',
                          style: GoogleFonts.lato(
                            color: isSel ? Colors.white : _brownDark,
                            fontSize: 18,
                            fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          Positioned(
            left: 5,
            child: IconButton(
              icon: const Icon(Icons.chevron_left, color: _brownDark, size: 28),
              onPressed: () => _select(_selectedIndex - 1),
            ),
          ),
          Positioned(
            right: 5,
            child: IconButton(
              icon: const Icon(Icons.chevron_right, color: _brownDark, size: 28),
              onPressed: () => _select(_selectedIndex + 1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerList(PrayerTimesProvider provider, Map<String, String> times) {
    final list = times.entries.toList();
    if (list.isEmpty) {
        return Center(child: Text(AppLocalizations.of(context).calculatingTimes));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
      itemCount: list.length + 1,
      itemBuilder: (context, index) {
        if (index == list.length) {
          return _buildManualAlarmsSection(context);
        }
        final e = list[index];
        final name = e.key;
        final time = e.value;
        
        final prayerModel = provider.prayers.firstWhere(
          (p) => p.name == name,
          orElse: () => PrayerTime(name: name, arabicName: '', time: time, isPast: false, icon: Icons.access_time, color: _brownDark),
        );

        String? subtext;
        if (name == 'Dhuhr') subtext = AppLocalizations.of(context).canCombineWithAsr;
        if (name == 'Maghrib') subtext = AppLocalizations.of(context).canCombineWithIsha;

        return _buildPrayerCard(name, time, subtext, prayerModel, provider);
      },
    );
  }

  Widget _buildManualAlarmsSection(BuildContext context) {
    return Consumer<ManualAlarmProvider>(
      builder: (context, manual, _) {
        return Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.alarm_add, color: _gold, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context).customAlarms,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _brownDark,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _showAddManualAlarmDialog(context),
                    icon: const Icon(Icons.add, size: 20),
                    label: Text(AppLocalizations.of(context).add),
                    style: TextButton.styleFrom(foregroundColor: _brownDark),
                  ),
                ],
              ),
              Text(
                AppLocalizations.of(context).customAlarmsHint,
                style: GoogleFonts.lato(fontSize: 12, color: _brownMedium.withOpacity(0.85), height: 1.35),
              ),
              const SizedBox(height: 12),
              if (manual.alarms.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Center(
                    child: Text(
                      AppLocalizations.of(context).noCustomAlarms,
                      style: GoogleFonts.lato(color: _brownMedium.withOpacity(0.7)),
                    ),
                  ),
                )
              else
                ...manual.alarms.map((a) {
                  final tod = TimeOfDay(hour: a.hour, minute: a.minute);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: _cardColor,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: _brownMedium.withOpacity(0.08)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.notifications_active_outlined, color: a.enabled ? _gold : _brownMedium.withOpacity(0.35)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                a.label,
                                style: GoogleFonts.lato(fontSize: 15, fontWeight: FontWeight.bold, color: _brownDark),
                              ),
                              Text(
                                tod.format(context),
                                style: GoogleFonts.lato(fontSize: 13, color: _brownMedium),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: a.enabled,
                          activeThumbColor: _gold,
                          onChanged: (v) => manual.toggleEnabled(a.id, v),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete_outline, color: _brownMedium.withOpacity(0.6)),
                          onPressed: () => manual.removeAlarm(a.id),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showAddManualAlarmDialog(BuildContext context) async {
    final manual = Provider.of<ManualAlarmProvider>(context, listen: false);
    final controller = TextEditingController(text: AppLocalizations.of(context).reminder);
    TimeOfDay time = TimeOfDay.now();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) {
          return AlertDialog(
            backgroundColor: _cardColor,
            title: Text(AppLocalizations.of(context).newAlarm, style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold, color: _brownDark)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: controller,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context).label,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    tileColor: Colors.white,
                    title: Text(AppLocalizations.of(context).time, style: GoogleFonts.lato(color: _brownDark, fontWeight: FontWeight.w600)),
                    trailing: Text(
                      time.format(context),
                      style: GoogleFonts.lato(fontWeight: FontWeight.bold, color: _brownDark),
                    ),
                    onTap: () async {
                      final t = await showTimePicker(
                        context: ctx,
                        initialTime: time,
                        builder: (c, child) => Theme(
                          data: Theme.of(c).copyWith(colorScheme: ColorScheme.light(primary: _brownDark, secondary: _gold)),
                          child: child!,
                        ),
                      );
                      if (t != null) setSt(() => time = t);
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(AppLocalizations.of(context).cancel, style: GoogleFonts.lato(color: _brownMedium))),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: _brownDark),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(AppLocalizations.of(context).save),
              ),
            ],
          );
        },
      ),
    );

    if (confirmed == true && context.mounted) {
      await manual.addAlarm(label: controller.text, hour: time.hour, minute: time.minute);
    }
    controller.dispose();
  }

  Widget _buildPrayerCard(String name, String time, String? subtext, PrayerTime model, PrayerTimesProvider provider) {
    IconData icon;
    Color iconColor;
    
    switch (name) {
      case 'Fajr': icon = Icons.brightness_3_outlined; iconColor = const Color(0xFF5B8FBF); break;
      case 'Sunrise': icon = Icons.wb_twilight_outlined; iconColor = const Color(0xFFC8973A); break;
      case 'Dhuhr': icon = Icons.wb_sunny_outlined; iconColor = const Color(0xFFB85C00); break;
      case 'Asr': icon = Icons.wb_cloudy_outlined; iconColor = const Color(0xFF5A8A5A); break;
      case 'Sunset': icon = Icons.wb_twilight_rounded; iconColor = const Color(0xFFB85C38); break;
      case 'Maghrib': icon = Icons.stars_outlined; iconColor = const Color(0xFF8B5E8B); break;
      case 'Isha': icon = Icons.brightness_2_outlined; iconColor = const Color(0xFF3D7A72); break;
      default: icon = Icons.access_time; iconColor = _brownMedium;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _brownMedium.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  prayerName(AppLocalizations.of(context), name),
                  style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.bold, color: _brownDark),
                ),
                if (subtext != null)
                  Text(
                    subtext,
                    style: GoogleFonts.lato(fontSize: 11, color: _brownMedium.withOpacity(0.6)),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                time,
                style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold, color: _brownDark),
              ),
            ],
          ),
          const SizedBox(width: 8),
          if (name != 'Sunrise' && name != 'Sunset')
            GestureDetector(
              onTap: () {
                final settings = Provider.of<SettingsProvider>(context, listen: false);
                provider.toggleAlarm(name, isAzanEnabled: settings.isAzanEnabled);
              },
              child: Container(
                padding: const EdgeInsets.all(4),
                child: Icon(
                  model.isAlarmEnabled ? Icons.notifications_active : Icons.notifications_off_outlined,
                  color: model.isAlarmEnabled ? _gold : _brownMedium.withOpacity(0.2),
                  size: 20,
                ),
              ),
            ),
        ],
      ),
    );
  }
}


