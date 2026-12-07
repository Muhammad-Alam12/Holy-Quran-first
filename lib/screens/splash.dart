
import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../ad_manager/ad_manager_class.dart';
import '../ad_manager/ad_unit_ids.dart';
import '../l10n/app_localizations.dart';
import '../services/app_bootstrap.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  AppOpenAd? _appOpenAd;
  bool _hasNavigated = false;
  Timer? _timeoutTimer;

  @override
  void initState() {
    super.initState();

    _startTimeout();
    // v1.1.0: ad ids come from Remote Config, which now initialises after the
    // first frame (see AppBootstrap); load the ads once it is ready.
    AppBootstrap.ready.then((_) {
      if (!mounted || _hasNavigated) return;
      _loadAppOpenAd();

      // 🔹 Preload other ads as well
      AdManager.initializeAds(context);
    });
  }

  /// ⏱ If ad not shown in 5 seconds → navigate
  void _startTimeout() {
    _timeoutTimer = Timer(const Duration(seconds: 8), () {
      print("⏱ Timeout reached — navigating");
      _navigateToHome();
    });
  }

  /// Load App Open Ad
  void _loadAppOpenAd() {
    final adId = AdUnitIds.appOpenAdID;
    if (adId.isEmpty) {
      print("⚠️ App Open Ad ID is empty — Firebase not ready. Skipping ad.");
      _navigateToHome();
      return;
    }
    AppOpenAd.load(
      adUnitId: adId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          print("✅ App Open Ad Loaded!");
          _appOpenAd = ad;
          _showAppOpenAd();
        },
        onAdFailedToLoad: (error) {
          print("❌ Failed to load App Open Ad: $error");
          _navigateToHome();
        },
      ),
    );
  }

  /// Show Ad
  void _showAppOpenAd() {
    if (_appOpenAd == null) {
      _navigateToHome();
      return;
    }

    _timeoutTimer?.cancel();

    _appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _navigateToHome();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        print("❌ Ad failed to show: $error");
        ad.dispose();
        _navigateToHome();
      },
    );

    _appOpenAd!.show();
    _appOpenAd = null;
  }

  /// Navigate safely (only once)
  void _navigateToHome() {
    if (!mounted || _hasNavigated) return;

    _hasNavigated = true;
    _timeoutTimer?.cancel();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const HomeScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _timeoutTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFF1B4332),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/home/quran.png',
              width: 300,
              height: 300,
              fit: BoxFit.contain,
            ),
            SizedBox(height: 20),
            Text(
              l.appTitle,
              style: GoogleFonts.playfairDisplay(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 10),
            Text(
              l.splashSubtitle,
              style: GoogleFonts.poppins(fontSize: 16, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}

