import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/i18n/l10n.dart';
import '../../../../core/services/settings_service.dart';
import '../../../../core/utils/hijri_utils.dart';
import '../../../../first/ad_manager/banner_ads.dart';
import '../../../../first/ad_manager/controller_ads.dart';
import '../../../../first/app_bootstrap.dart';
import '../../../amal/amal_data.dart';
import '../../../calendar/calendar.dart';
import '../../../shell/main_shell.dart';
import '../../../prayer/location_service.dart';
import '../../../prayer/prayer_service.dart';

/// The next occasion and how many days until it.
class UpcomingOccasion {
  const UpcomingOccasion(this.event, this.daysLeft, this.hijriYear);
  final ShiaEvent event;
  final int daysLeft;
  final int hijriYear;
}

/// v1.2.0 Home logic on Tawalla's services: next prayer from PrayerService,
/// place from LocationService, Hijri date from HijriUtils (with the
/// moon-sighting adjustment) and occasions from CalendarService's
/// shia_events.json "upcoming" logic. The page only draws FIRST's look.
class HomeController extends GetxController {
  final SettingsService settings = Get.find<SettingsService>();
  PrayerService get prayer => Get.find<PrayerService>();
  LocationService get location => Get.find<LocationService>();
  CalendarService get calendar => Get.find<CalendarService>();

  final Rx<DateTime> today = DateTime.now().obs;
  final Rx<HijriCalendar> hijri = HijriCalendar.now().obs;
  final Rxn<UpcomingOccasion> nextOccasion = Rxn<UpcomingOccasion>();
  final RxList<ShiaEvent> todayEvents = <ShiaEvent>[].obs;

  /// v1.5.0: Tasbih counted today (the tasbih screen's own saved history)
  /// and the number of a'mal of this Hijri month.
  final RxInt tasbihToday = 0.obs;
  final RxInt amalThisMonth = 0.obs;

  Timer? _clock;

  @override
  void onInit() {
    super.onInit();
    _refresh();
    ever(settings.hijriAdjustment, (_) => _refresh());
    _clock = Timer.periodic(const Duration(minutes: 1), (_) {
      final now = DateTime.now();
      if (now.day != today.value.day) {
        _refresh();
      } else {
        today.value = now;
        refreshTasbih();
      }
    });
    _loadAmal();
    if (Get.isRegistered<BannerAdManager>()) {
      // v1.4.0 fix: Home is built as soon as the splash ends, often before
      // the ad config (Firebase) and the Mobile Ads SDK are ready; the
      // banner id was then empty and Home's banner never loaded. Load it
      // once AppBootstrap is ready (immediately when it already is).
      if (AppBootstrap.started) {
        AppBootstrap.ready.then((_) {
          if (!isClosed) Get.find<BannerAdManager>().loadBannerAd();
        });
      } else {
        Get.find<BannerAdManager>().loadBannerAd();
      }
    }
  }

  void _refresh() {
    // v1.5.1: a new day or a time-zone change can change the regional
    // Hijri adjustment (no-op redraw when it stays the same).
    settings.refreshHijri();
    final now = DateTime.now();
    today.value = now;
    final h = HijriUtils.fromGregorian(
      now,
      adjustment: settings.hijriAdjustment.value,
    );
    hijri.value = h;
    refreshTasbih();
    todayEvents.assignAll(calendar.on(h.hMonth, h.hDay));
    final up = calendar.upcoming(
      h,
      count: 1,
      adjustment: settings.hijriAdjustment.value,
    );
    if (up.isEmpty) {
      nextOccasion.value = null;
    } else {
      final (e, days) = up.first;
      final key = e.month * 100 + e.day;
      final year = key >= h.hMonth * 100 + h.hDay ? h.hYear : h.hYear + 1;
      nextOccasion.value = UpcomingOccasion(e, days, year);
    }
  }

  /// Reads today's tasbih count from the tasbih history (same key and
  /// format as TasbeehController; read only).
  void refreshTasbih() {
    try {
      final raw = settings.prefs.getString('tasbeeh_history');
      if (raw == null) {
        tasbihToday.value = 0;
        return;
      }
      final map = jsonDecode(raw) as Map;
      final d = DateTime.now();
      final key =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      tasbihToday.value = (map[key] as num?)?.toInt() ?? 0;
    } catch (_) {
      tasbihToday.value = 0;
    }
  }

  Future<void> _loadAmal() async {
    try {
      final months = await AmalRepository.load();
      for (final m in months) {
        if (m.month == hijri.value.hMonth) {
          amalThisMonth.value = m.entries.length;
        }
      }
    } catch (_) {}
  }

  /// Gregorian date of the next occasion (with the moon-sighting
  /// adjustment), for the calendar-page card.
  DateTime? get nextOccasionDate {
    final n = nextOccasion.value;
    if (n == null) return null;
    final d = DateTime.now();
    return DateTime(d.year, d.month, d.day + n.daysLeft);
  }

  /// Switches the dock to [tab] (or opens the screen on its own when Home
  /// is shown outside the shell, e.g. in tests).
  void openTab(ShellTab tab, String route) {
    final shell = ShellController.maybe;
    if (shell == null) {
      open(route);
    } else {
      shell.select(tab);
    }
  }

  /// Next prayer name (localized) and time, or FIRST's placeholders when
  /// no location is set yet.
  String get nextPrayerName {
    final n = prayer.next.value;
    return n == null ? 'Next Prayer'.tr : n.name.tr;
  }

  String get nextPrayerTime {
    final n = prayer.next.value;
    return n == null ? '-' : L10n.time(n.at);
  }

  String get locationLabel => location.hasLocation
      ? L10n.place(location.label.value)
      : 'Set location'.tr;

  /// FIRST's Home buttons count towards the every-3rd-tap interstitial.
  void open(String route, {dynamic arguments}) {
    if (Get.isRegistered<InterAdController>()) {
      Get.find<InterAdController>().onTapped();
    }
    Get.toNamed(route, arguments: arguments);
  }

  void openCalendar() => open(AppRoutes.calendar);

  @override
  void onClose() {
    _clock?.cancel();
    if (Get.isRegistered<BannerAdManager>()) {
      Get.find<BannerAdManager>().disposeBannerAd();
    }
    super.onClose();
  }
}
