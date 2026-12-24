import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../first/ad_manager/ads_remote_config.dart';
import '../../first/app_bootstrap.dart';
import 'legal_pages.dart';

enum LegalLink { privacy, terms }

/// v1.5.0: Privacy Policy and Terms & Conditions open the pages whose links
/// are kept in the Firebase Realtime Database (project quranapp-52f65),
/// read by FIRST's Config at start-up:
///  * `privacyUrl` → Privacy Policy
///  * `trem`       → Terms & Conditions (FIRST v1.0.4's key)
/// The last links read are cached on the phone (their own new keys, nothing
/// existing is renamed), so the pages also open when Firebase cannot be
/// reached. Only when no link has ever been read (first start offline) does
/// the app show its bundled text instead.
class LegalLinks {
  LegalLinks._();

  static const privacyCacheKey = 'legal_privacy_url';
  static const termsCacheKey = 'legal_terms_url';

  /// A usable web link (http/https with a host); anything else (empty,
  /// placeholder text) is ignored.
  static bool isWebLink(String? s) {
    if (s == null) return false;
    final u = Uri.tryParse(s.trim());
    return u != null &&
        (u.scheme == 'https' || u.scheme == 'http') &&
        u.host.isNotEmpty;
  }

  static String _fromConfig(LegalLink l) =>
      l == LegalLink.privacy ? Config.privacyUrl : Config.trem;

  static String _key(LegalLink l) =>
      l == LegalLink.privacy ? privacyCacheKey : termsCacheKey;

  /// Saves the links Firebase gave this session.
  static Future<void> remember() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final l in LegalLink.values) {
        final v = _fromConfig(l).trim();
        if (isWebLink(v)) await prefs.setString(_key(l), v);
      }
    } catch (e) {
      debugPrint('LegalLinks.remember: $e');
    }
  }

  /// The link to open: Firebase's value now, else the cached one.
  static Future<String?> url(LegalLink l) async {
    var v = _fromConfig(l).trim();
    if (!isWebLink(v) && AppBootstrap.started) {
      // Config may still be loading right after start-up.
      try {
        await AppBootstrap.ready.timeout(const Duration(seconds: 4));
      } catch (_) {}
      v = _fromConfig(l).trim();
    }
    if (isWebLink(v)) {
      unawaited(remember());
      return v;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(_key(l));
      if (isWebLink(cached)) return cached;
    } catch (_) {}
    return null;
  }

  /// Opens the page in the browser; the bundled text only as a last resort.
  static Future<void> open(LegalLink l) async {
    final link = await url(l);
    if (link != null) {
      try {
        final ok = await launchUrl(
          Uri.parse(link),
          mode: LaunchMode.externalApplication,
        );
        if (ok) return;
        if (await launchUrl(
          Uri.parse(link),
          mode: LaunchMode.inAppBrowserView,
        )) {
          return;
        }
      } catch (e) {
        debugPrint('LegalLinks.open: $e');
      }
    }
    await Get.to<void>(
      () => l == LegalLink.privacy
          ? const PrivacyPolicyPage()
          : const TermsPage(),
    );
  }
}
