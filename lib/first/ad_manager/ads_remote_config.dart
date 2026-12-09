import 'package:flutter/foundation.dart';
import 'package:firebase_database/firebase_database.dart';

class Config {
  static final DatabaseReference _dbRef =
  FirebaseDatabase.instance.ref();

  // 🔹 Ads
  static String interAd = "";
  static String bannerAd = "";
  static String openAd = "";
  static String rewardedAd = "";
  static String nativeAd = "";
  static String collapsibleAd = "";

  // 🔹 App info

  static String appUrl = "";
  static String privacyUrl = "";
  static String trem = "";
  static String supportEmail = "";

  static Future<void> initConfig() async {
    try {
      final snapshot = await _dbRef.get();

      if (!snapshot.exists || snapshot.value == null) {
        debugPrint("⚠️ No data found in Firebase at path: ${_dbRef.path}");
        return;
      }

      final Map<String, dynamic> data =
      Map<String, dynamic>.from(snapshot.value as Map);

      // 🔹 Ads
      interAd = _getString(data, "interAd");
      bannerAd = _getString(data, "bannerAd");
      openAd = _getString(data, "openAd");
      rewardedAd = _getString(data, "rewardedAd");
      nativeAd = _getString(data, "nativeAd");
      collapsibleAd = _getString(data, "collapsibleBannerAd");


      appUrl = _getString(data, "apparel");
      privacyUrl = _getString(data, "privacyUrl");
      trem = _getString(data, "trem");
      supportEmail = _getString(data, "supportemail");
      debugPrint("✅ Firebase Config Loaded Successfully");
      _logAll();

    } catch (e) {
      debugPrint("❌ Failed to load config: $e");
    }
  }

  /// 🔹 Safe string reader
  static String _getString(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value == null) return "";
    return value.toString().replaceAll('"', '').trim();
  }

  /// 🔹 Debug print
  static void _logAll() {
    debugPrint("""
========== CONFIG ==========

APP URL: $appUrl
PRIVACY: $privacyUrl
TERMS: $trem
SUPPORT: $supportEmail

INTER AD: $interAd
BANNER AD: $bannerAd
OPEN AD: $openAd
REWARDED AD: $rewardedAd
NATIVE AD: $nativeAd
COLLAPSIBLE AD: $collapsibleAd
============================
""");
  }
}
