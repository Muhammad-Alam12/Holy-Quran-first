// import 'package:flutter/cupertino.dart';
// import 'ad_manager_class.dart';
//
// class InterAdController with ChangeNotifier {
//   int tap = 0;
//
//   void onTapped() {
//     tap++;
//     debugPrint("📲 onTapped called. tap: $tap");
//
//     if (tap % 3 == 0) {
//       debugPrint("🚀 Showing Interstitial Ad at tap $tap");
//       AdManager.interstitialAdManager.showInterstitialAd();
//     }
//
//     notifyListeners();
//   }
// }
import 'package:flutter/cupertino.dart';
import 'ad_manager_class.dart';

class InterAdController with ChangeNotifier {
  int tap = 0;

  void onTapped() {
    tap++;

    debugPrint("📲 onTapped called. Tap: $tap");

    if (tap % 3 == 0) {
      debugPrint("🚀 Showing Interstitial Ad at tap $tap");
      AdManager.interstitialAdManager.showInterstitialAd();
    }

    notifyListeners();
  }
}