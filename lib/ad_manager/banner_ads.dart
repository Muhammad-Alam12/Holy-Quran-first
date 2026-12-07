import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'ad_unit_ids.dart';

class BannerAdManager extends ChangeNotifier {
  BannerAd? _bannerAd;
  bool _isBannerAdReady = false;

  BannerAd? get bannerAd => _bannerAd;
  bool get isAdReady => _isBannerAdReady;

  void loadBannerAd() {
    final bannerAdUnitId = AdUnitIds.bannerAdId;
    if (bannerAdUnitId.isEmpty) {
      debugPrint("⚠️ Banner Ad ID is empty — skipping load. Firebase may not be ready.");
      return;
    }
    _bannerAd = BannerAd(
      size: AdSize.banner,
      adUnitId: bannerAdUnitId,
      listener: BannerAdListener(
        onAdLoaded: (Ad ad) {
          _isBannerAdReady = true;
          notifyListeners();
        },
        onAdFailedToLoad: (Ad ad, LoadAdError error) {
          ad.dispose();
          _isBannerAdReady = false;
          notifyListeners();
          debugPrint('Failed to load a banner ad: ${error.message}');
        },
      ),
      request: const AdRequest(),
    )..load();
  }

  void disposeBannerAd() {
    _bannerAd?.dispose();
    _isBannerAdReady = false;
    notifyListeners();
  }
}
/*
  bannerAdWidget(context),
 */
/*
where it cuse used
@override
  void initState() {
    super.initState();
    final bannerManager = Provider.of<BannerAdManager>(context, listen: false);
    bannerManager.loadBannerAd();
  }

  @override
  void dispose() {
    final bannerManager = Provider.of<BannerAdManager>(context, listen: false);
    bannerManager.disposeBannerAd();
    super.dispose();
  }

 */