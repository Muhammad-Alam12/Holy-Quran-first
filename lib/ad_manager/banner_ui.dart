import 'package:flutter/cupertino.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

import 'banner_ads.dart';

Widget bannerAdWidget(BuildContext context) {
  final bannerManager = Provider.of<BannerAdManager>(context);

  if (bannerManager.isAdReady && bannerManager.bannerAd != null) {
    return Container(
      alignment: Alignment.center,
      width: bannerManager.bannerAd!.size.width.toDouble(),
      height: bannerManager.bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: bannerManager.bannerAd!),
    );
  } else {
    return const SizedBox.shrink(); // or loading indicator
  }
}
