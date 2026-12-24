import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'ad_unit_ids.dart';
import 'ads_remote_config.dart';

class AppOpenAdManager {
  AppOpenAd? _appOpenAd;
  bool _isShowingAd = false;
  bool isInterstitialAdShowing = false; // Flag for Interstitial Ad

  // v1.4.0 fix: one request at a time.
  bool _loading = false;

  void loadAppOpenAd() {
    if (_loading || _appOpenAd != null) return;
    final adId = AdUnitIds.appOpenAdID;
    if (adId.isEmpty) {
      debugPrint("⚠️ App Open Ad ID is empty — skipping load. Firebase may not be ready.");
      return;
    }
    debugPrint("Try to load App Open Ad: $adId");
    _loading = true;
    AppOpenAd.load(
      adUnitId: adId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _loading = false;
          _appOpenAd = ad;
          debugPrint("App Open Ad Loaded Successfully.");
        },
        onAdFailedToLoad: (error) {
          _loading = false;
          debugPrint("Failed to load App Open Ad: ${error.code} ${error.message}");
          debugPrint("🧪 App Open Ad Unit from Firebase: ${Config.openAd}");
        },
      ),
    );
  }

  // Show the App Open Ad when the app is resumed
  /// v1.2.0 splash flow (FIRST's v1.1.0 behaviour): once the ad config is
  /// ready, load an app-open ad and show it; completes when it is dismissed,
  /// fails, or [timeout] passes, so the splash then moves on.
  Future<void> showOnLaunch(Future<void> configReady,
      {Duration timeout = const Duration(seconds: 6)}) async {
    final done = Completer<void>();
    void finish() {
      if (!done.isCompleted) done.complete();
    }

    final timer = Timer(timeout, finish);
    configReady.then((_) {
      final adId = AdUnitIds.appOpenAdID;
      if (adId.isEmpty || done.isCompleted) return finish();
      AppOpenAd.load(
        adUnitId: adId,
        request: const AdRequest(),
        adLoadCallback: AppOpenAdLoadCallback(
          onAdLoaded: (ad) {
            if (done.isCompleted) {
              _appOpenAd ??= ad; // keep it for the next resume
              return;
            }
            timer.cancel();
            ad.fullScreenContentCallback = FullScreenContentCallback(
              onAdShowedFullScreenContent: (_) => _isShowingAd = true,
              onAdDismissedFullScreenContent: (a) {
                _isShowingAd = false;
                a.dispose();
                finish();
              },
              onAdFailedToShowFullScreenContent: (a, e) {
                _isShowingAd = false;
                a.dispose();
                finish();
              },
            );
            ad.show();
          },
          onAdFailedToLoad: (_) => finish(),
        ),
      );
    }, onError: (_) => finish());
    await done.future;
    timer.cancel();
  }

  void showAppOpenAdIfAvailable() {
    if (_isShowingAd || isInterstitialAdShowing) return;
    if (_appOpenAd == null) {
      // v1.4.0 fix: after a failed load nothing ever requested another
      // app-open ad; request one now for the next return to the app.
      loadAppOpenAd();
      return;
    }

    _appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        _isShowingAd = true;
      },
      onAdDismissedFullScreenContent: (ad) {
        _isShowingAd = false;
        _disposeAd();
        loadAppOpenAd(); // Preload the next App Open Ad
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('Failed to show app open ad: $error');
        _isShowingAd = false;
        _disposeAd();
        loadAppOpenAd(); // v1.4.0 fix: preload the next one
      },
    );

    _appOpenAd!.show();
  }

  void _disposeAd() {
    _appOpenAd?.dispose();
    _appOpenAd = null;
  }

  void dispose() {
    _disposeAd();
  }
}
