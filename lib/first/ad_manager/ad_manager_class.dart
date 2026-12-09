

import 'app_open_ad.dart';
import 'banner_ads.dart';
import 'inter_ad_manager.dart';

class AdManager{
  static final AppOpenAdManager appOpenAdManager = AppOpenAdManager();
  static final InterstitialAdManager interstitialAdManager = InterstitialAdManager();
  static final BannerAdManager bannerAdManager = BannerAdManager();


  static void initializeAds() {
     appOpenAdManager.loadAppOpenAd();
     interstitialAdManager.loadInterstitialAd();
  }

  static void disposeAds() {
    appOpenAdManager.dispose();
    interstitialAdManager.dispose();
  }
}




