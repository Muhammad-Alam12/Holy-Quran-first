import 'package:flutter/foundation.dart';
import 'dart:developer';
import 'ads_remote_config.dart';

class AdUnitIds {
  static String get appOpenAdID => _getAdUnitId('app-open-ad');
  static String get bannerAdId => _getAdUnitId('banner-ad');
  static String get interAddId => _getAdUnitId('inter-ad');
  static String get nativeAdId => _getAdUnitId('native-ad');
  static String get rewardedAdId => _getAdUnitId('rewarded-ad');
  static String get collapsibleBannerAdId => _getAdUnitId('collapsible-banner-ad');

  static String _getAdUnitId(String adId) {
    String unitId = "";
    switch (adId) {
      case 'app-open-ad':
        unitId = Config.openAd;
        break;
      case 'banner-ad':
        unitId = Config.bannerAd;
        break;
      case 'inter-ad':
        unitId = Config.interAd;
        break;
      case 'native-ad':
        unitId = Config.nativeAd;
        break;
      case 'rewarded-ad':
        unitId = Config.rewardedAd;
        break;
      case 'collapsible-banner-ad':
        unitId = Config.collapsibleAd;
        break;
      default:
        throw UnsupportedError("Unknown ad ID: $adId");
    }
    
    if (unitId.isEmpty) {
      debugPrint("⚠️ WARNING: Ad Unit ID for '$adId' is EMPTY. Check Firebase Config.");
    } else {
      debugPrint("📡 Fetching Ad Unit ID for '$adId': $unitId");
    }
    
    return unitId;
  }


  /// 🔍 Debug tool to print all ad unit IDs loaded from Firebase
  static void printAdUnits() {
    log('📡 Firebase Ad Unit IDs:');
    log('App Open Ad: ${Config.openAd}');
    log('Banner Ad: ${Config.bannerAd}');
    log('Interstitial Ad: ${Config.interAd}');
    log('Rewarded Ad: ${Config.rewardedAd}');
    log('Native Ad: ${Config.nativeAd}');
    log('Collapsible Banner Ad: ${Config.collapsibleAd}');
  }
}
