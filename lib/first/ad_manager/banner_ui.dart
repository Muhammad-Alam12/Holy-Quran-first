import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'banner_ads.dart';

/// FIRST's Home banner slot (same size and placement as v1.0.4 / v1.1.0).
/// v1.2.0: the manager is a GetX-registered ChangeNotifier instead of a
/// Provider.
Widget bannerAdWidget(BuildContext context) {
  final bannerManager = Get.find<BannerAdManager>();
  return ListenableBuilder(
    listenable: bannerManager,
    builder: (context, _) {
      if (bannerManager.isAdReady && bannerManager.bannerAd != null) {
        return Container(
          alignment: Alignment.center,
          width: bannerManager.bannerAd!.size.width.toDouble(),
          height: bannerManager.bannerAd!.size.height.toDouble(),
          child: AdWidget(ad: bannerManager.bannerAd!),
        );
      }
      return const SizedBox.shrink();
    },
  );
}
