import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';




import '../screens/splash.dart';
import 'ad_unit_ids.dart';


class AppOpenSplashManager {
  final completer = Completer<void>();
  AppOpenAd? _appOpenAd;

  Future<void> appOpenSplash(BuildContext context) async {
    print("****+++++++++++++++++********");
    print(AdUnitIds.appOpenAdID,);
    AppOpenAd.load(
      adUnitId: AdUnitIds.appOpenAdID,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _appOpenAd = ad;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) async {
              disposeAd();
              await Future.delayed(Duration(milliseconds: 100));
              //if (context.mounted) navigateToHome(context);
            },
            onAdFailedToShowFullScreenContent: (ad, error) async {
              debugPrint('Ad failed to show: $error');
              disposeAd();
              await Future.delayed(Duration(milliseconds: 300));
              //if (context.mounted) navigateToHome(context);
            },
          );
          _appOpenAd!.show();
        },
        onAdFailedToLoad: (error) async {
          debugPrint('Try to load Open Add: ${AdUnitIds.appOpenAdID}');
          debugPrint('AppOpenAd failed to load: $error');
          await Future.delayed(Duration(milliseconds: 300));
          if (context.mounted)
            SplashScreen();

            //EmptyTab();
        }, // ✅ Move to home even if ad fails
      ),
    );

    return completer.future;
  }

  // void navigateToHome(BuildContext context) {
  //   Future.microtask(() {
  //     if (context.mounted) {
  //       Future.delayed(Duration(milliseconds: 300));
  //       Navigator.of(context).pushReplacement(
  //         MaterialPageRoute(builder: (_) => ())
  //             //MyHomePage(title: "Home Page")),
  //       );
  //     }
  //   });
  // }

  void disposeAd() {
    _appOpenAd?.dispose();
    _appOpenAd = null;
  }

  void dispose() {
    disposeAd();
  }
}
