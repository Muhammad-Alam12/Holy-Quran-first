
import 'package:flutter/src/widgets/framework.dart';

import 'app_open_ad.dart';
import 'app_open_splash.dart';
import 'banner_ads.dart';
import 'inter_ad_manager.dart';

class AdManager{
  static final AppOpenSplashManager appOpenSplashManager = AppOpenSplashManager();
  static final AppOpenAdManager appOpenAdManager = AppOpenAdManager();
  static final InterstitialAdManager interstitialAdManager = InterstitialAdManager();
  static final BannerAdManager bannerAdManager = BannerAdManager();


  static Future<void> initializeAds(BuildContext context) async {
     appOpenAdManager.loadAppOpenAd();
     interstitialAdManager.loadInterstitialAd();
  }

  static void disposeAds() {
    appOpenAdManager.dispose();
    interstitialAdManager.dispose();
  }
}




