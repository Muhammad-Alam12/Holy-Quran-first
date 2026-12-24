import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../core/services/settings_service.dart';
import '../core/utils/hijri_region.dart';

/// v1.5.1: optional Hijri offsets from FIRST's own Realtime Database config
/// (project quranapp-52f65), the same JSON the ad config is read from.
///
/// SECOND keeps no remote Hijri offset (its adjustment is manual only, and
/// its Remote Config project is not used here). FIRST reads one optional
/// key, READ ONLY (nothing is ever written):
///
///   "hijriAdjustment": -1                      every region
///   "hijriAdjustment": {"PK": -1, "default": 0} per ISO country code
///
/// Absent key (as today): the built-in regional defaults apply. The value
/// is cached on the phone so it also works offline. It only changes the
/// automatic adjustment; a manual choice in Settings always wins.
class HijriRemote {
  HijriRemote._();

  static const String key = 'hijriAdjustment';

  static Future<void> fetch() async {
    if (!Get.isRegistered<SettingsService>()) return;
    try {
      final snap = await FirebaseDatabase.instance
          .ref(key)
          .get()
          .timeout(const Duration(seconds: 8));
      final parsed = snap.exists ? HijriRegion.parseRemote(snap.value) : null;
      await Get.find<SettingsService>().setHijriRemote(parsed);
      debugPrint('Hijri remote offsets: ${parsed ?? 'none (local defaults)'}');
    } catch (e) {
      // Offline / not reachable: keep the cached value.
      debugPrint('Hijri remote offsets not read: $e');
    }
  }
}
