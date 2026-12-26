import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../first/rescoures/appcolor.dart';
import '../constants/app_info.dart';
import '../theme/app_colors.dart';

/// v1.4.0 (from SECOND v1.6 "Donate now"): no payment in the app. The
/// button opens the user's e-mail app with a message to the developer, who
/// replies with the ways to support. FIRST has no Remote Config, so the
/// card is always available; the address is [AppInfo.contactEmail].
class Donate {
  Donate._();

  static const _intents = MethodChannel('shia_companion/intents');

  static String get email => AppInfo.contactEmail;

  static String get message =>
      '@app is free. If it benefits you, you can support its upkeep and new content.'
          .trParams({'app': AppInfo.name.tr});

  /// Opens the e-mail app; copies the address when there is none.
  static Future<void> writeEmail() async {
    final to = email;
    bool ok;
    try {
      ok =
          await _intents.invokeMethod<bool>('email', {
            'to': to,
            'subject': 'I would like to support @app'.trParams({
              'app': AppInfo.name,
            }),
            'body': [
              'Assalamu alaikum,'.tr,
              'I would like to donate to support @app (version @version). Please tell me how I can send my support.'
                  .trParams({'app': AppInfo.name, 'version': AppInfo.version}),
              'JazakAllah'.tr,
            ].join('\n\n'),
          }) ??
          false;
    } on PlatformException {
      ok = false;
    } on MissingPluginException {
      ok = false;
    }
    if (!ok) {
      await Clipboard.setData(ClipboardData(text: to));
      Get.snackbar(
        'Copied'.tr,
        to,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    }
  }
}

/// Home card in FIRST's Home look (white rounded card, brown and gold).
class DonateCard extends StatelessWidget {
  const DonateCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('donate-card'),
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: Appcolor.goldAccent.withValues(alpha: 0.35),
        ),
        boxShadow: [
          BoxShadow(
            color: Appcolor.brown800.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.favorite_rounded,
                color: Appcolor.goldAccent,
                size: 24,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Support @app'.trParams({'app': AppInfo.name.tr}),
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF3E2723),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            Donate.message,
            style: GoogleFonts.lato(
              fontSize: 13,
              height: 1.4,
              color: Appcolor.brown600,
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.icon(
              key: const Key('donate-now'),
              style: FilledButton.styleFrom(
                backgroundColor: Appcolor.prayerCardBg,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.mail_outline_rounded, size: 18),
              label: Text('Donate now'.tr),
              onPressed: Donate.writeEmail,
            ),
          ),
        ],
      ),
    );
  }
}

/// Settings entry.
class DonateTile extends StatelessWidget {
  const DonateTile({super.key});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      key: const Key('donate-tile'),
      leading: const Icon(Icons.favorite_rounded, color: AppColors.accent),
      title: Text('Donate now'.tr),
      subtitle: Text('Write to the developer to support the app'.tr),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: Donate.writeEmail,
    );
  }
}
