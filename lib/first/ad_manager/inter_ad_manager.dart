import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'ad_manager_class.dart';
import 'ad_unit_ids.dart';

class InterstitialAdManager {
  InterstitialAd? _interstitialAd;

  void loadInterstitialAd() {
    final interstitialAdUnitId = AdUnitIds.interAddId;
    if (interstitialAdUnitId.isEmpty) {
      debugPrint("⚠️ Interstitial Ad ID is empty — skipping load. Firebase may not be ready.");
      return;
    }
    debugPrint("🎯 Trying to load Interstitial Ad with ID: $interstitialAdUnitId");

    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          debugPrint("✅ Interstitial Ad successfully loaded!");
        },
        onAdFailedToLoad: (error) {
          debugPrint("❌ Failed to load Interstitial Ad: ${error.message}");
        },
      ),
    );
  }


  void showInterstitialAd() {
    if (_interstitialAd == null) {
      return;
    }

    // Notify AppOpenAdManager that an Interstitial Ad is active
    AdManager.appOpenAdManager.isInterstitialAdShowing = true;

    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {},
      onAdDismissedFullScreenContent: (ad) {
        AdManager.appOpenAdManager.isInterstitialAdShowing =
            false; // Reset the flag
       _disposeAd();
        loadInterstitialAd(); // Preload the next Interstitial Ad
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        AdManager.appOpenAdManager.isInterstitialAdShowing =
            false;
        _disposeAd();
      },
    );

    _interstitialAd!.show();
  }
  void _disposeAd() {
    _interstitialAd?.dispose();
    _interstitialAd = null;
  }

  void dispose() {
    _disposeAd();
  }
}
