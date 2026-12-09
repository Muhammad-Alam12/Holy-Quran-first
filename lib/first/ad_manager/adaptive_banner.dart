import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../app_bootstrap.dart';
import 'ad_unit_ids.dart';

/// v1.3.0 (v4 UI): an anchored adaptive banner for the bottom of list /
/// browse screens. Each screen owns its own [BannerAd] (an AdWidget can be
/// in the tree only once, and Home's banner stays mounted under pushed
/// routes). The unit id is the existing banner id from the Firebase config
/// (AdUnitIds.bannerAdId); nothing new is embedded.
///
/// AdMob policy: the banner sits below the content in its own strip with a
/// gap and a hairline above it, never over reading text, the tasbih tap
/// area or the Qibla compass, and takes no space until an ad has loaded.
/// It never loads in widget tests (AppBootstrap is not started there).
class AdaptiveBanner extends StatefulWidget {
  const AdaptiveBanner({super.key});

  @override
  State<AdaptiveBanner> createState() => _AdaptiveBannerState();
}

class _AdaptiveBannerState extends State<AdaptiveBanner> {
  BannerAd? _ad;
  bool _loaded = false;
  bool _requested = false;
  int _attempts = 0;
  Timer? _retry;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requested || !AppBootstrap.started) return;
    _requested = true;
    unawaited(_load());
  }

  Future<void> _load() async {
    await AppBootstrap.ready;
    if (!mounted) return;
    final unitId = AdUnitIds.bannerAdId;
    if (unitId.isEmpty) {
      // Config not fetched yet (offline): try again a little later.
      if (_attempts++ < 3) {
        _retry = Timer(const Duration(seconds: 20), () {
          if (mounted) unawaited(_load());
        });
      }
      return;
    }
    final width = MediaQuery.sizeOf(context).width.truncate();
    final size = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
      width,
    );
    if (!mounted || size == null) return;
    final ad = BannerAd(
      adUnitId: unitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() {
            _ad = ad as BannerAd;
            _loaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          debugPrint('Adaptive banner failed: ${error.message}');
        },
      ),
    );
    await ad.load();
  }

  @override
  void dispose() {
    _retry?.cancel();
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (!_loaded || ad == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Container(
      key: const Key('adaptive-banner'),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: theme.dividerColor)),
      ),
      padding: const EdgeInsets.only(top: 6),
      alignment: Alignment.center,
      child: SizedBox(
        width: ad.size.width.toDouble(),
        height: ad.size.height.toDouble(),
        child: AdWidget(ad: ad),
      ),
    );
  }
}
