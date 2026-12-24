import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'ad_manager_class.dart';
import 'ad_unit_ids.dart';

class InterstitialAdManager {
  InterstitialAd? _interstitialAd;
  // v1.4.0 fix: one request at a time.
  bool _loading = false;

  void loadInterstitialAd() {
    if (_loading || _interstitialAd != null) return;
    final interstitialAdUnitId = AdUnitIds.interAddId;
    if (interstitialAdUnitId.isEmpty) {
      debugPrint("⚠️ Interstitial Ad ID is empty — skipping load. Firebase may not be ready.");
      return;
    }
    _loading = true;
    debugPrint("🎯 Trying to load Interstitial Ad with ID: $interstitialAdUnitId");

    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _loading = false;
          _interstitialAd = ad;
          debugPrint("✅ Interstitial Ad successfully loaded!");
        },
        onAdFailedToLoad: (error) {
          _loading = false;
          debugPrint("❌ Failed to load Interstitial Ad: ${error.code} ${error.message}");
        },
      ),
    );
  }


  void showInterstitialAd() {
    if (_interstitialAd == null) {
      // v1.4.0 fix: a failed (or not yet made) request was never retried,
      // so after one no-fill the interstitial never showed again.
      loadInterstitialAd();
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
        loadInterstitialAd(); // v1.4.0 fix: preload the next one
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
