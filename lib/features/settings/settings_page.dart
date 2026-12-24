import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../core/constants/quran_languages.dart';
import '../../core/i18n/l10n.dart';
import '../../core/services/settings_service.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/ui_kit.dart';
import '../ai_chat/groq_service.dart';
import '../legal/legal_pages.dart';
import '../prayer/prayer_pages.dart';
import 'typography_page.dart';
import '../../core/widgets/app_backdrop.dart';
import '../../core/widgets/donate_card.dart';
import '../../core/widgets/mihrab_kit.dart';
import '../../core/constants/app_info.dart';
import '../../core/i18n/app_locales.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/hijri_utils.dart';
import 'package:url_launcher/url_launcher.dart';

/// v1.5.0 Settings ("More" in the dock): the four everyday choices as
/// tiles (language, appearance, Arabic font, translation), then grouped
/// cards (prayer times, reading, notifications, location, introduction,
/// about & legal), AI guide / rate / share tiles and Donate. Each setting
/// appears once and is saved with SettingsService / the prayer services as
/// before. The banner is pinned at the bottom, above the dock.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pad = _sidePadding(context);
    return Scaffold(
      backgroundColor: Rd.bg(context),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            RdPageHeader(
              title: 'Settings'.tr,
              subtitle: '@app · v@version'.trParams({
                'app': L10n.appName,
                'version': AppInfo.version,
              }),
              trailing: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  'assets/icon/app_icon.webp',
                  width: 48,
                  height: 48,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
            Expanded(
              child: AppBackdrop(
                banner: true,
                child: ListView(
                  key: const Key('settings-scroll'),
                  padding: EdgeInsets.fromLTRB(pad, 8, pad, 24),
                  children: [
                    const _QuickTiles(),
                    SettingsGroupHeader(
                      'Prayer times'.tr,
                      Icons.mosque_rounded,
                    ),
                    const PrayerMethodSettings(),
                    const PrayerAdjustmentSettings(),
                    const _HijriSection(),
                    const PrayerLocationSettings(),
                    const _ReadingSection(),
                    SettingsGroupHeader(
                      'Notifications'.tr,
                      Icons.notifications_rounded,
                    ),
                    const AzanAlertSettings(),
                    const CustomAlarmsLink(),
                    const ReminderSettings(),
                    const NotificationPermissionSettings(),
                    const SizedBox(height: 14),
                    const _ActionTiles(),
                    const _IntroSection(),
                    const AboutLinks(),
                    // v1.4.0 (from SECOND v1.6): Donate now (e-mail).
                    const DonateTile(),
                    const SizedBox(height: 16),
                    Text(
                      '@app\'s texts work offline. Religious texts are shown exactly as in their cited sources; machine translations are labelled.'
                          .trParams({'app': L10n.appName}),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A square settings tile: icon well, gold label, value in serif.
class _Tile extends StatelessWidget {
  const _Tile({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.onTap,
    this.bottom,
  });
  final String label;
  final String value;
  final IconData? icon;
  final VoidCallback? onTap;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return RdCard(
      onTap: onTap,
      radius: 24,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (icon != null) ...[RdIconWell(icon!, size: 38), const Spacer()],
          Text(
            Rd.caps(label),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Rd.eyebrow(context),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Rd.display(context, size: 19),
          ),
          if (bottom != null) ...[const Spacer(), bottom!],
        ],
      ),
    );
  }
}

class _QuickTiles extends StatelessWidget {
  const _QuickTiles();

  @override
  Widget build(BuildContext context) {
    final s = Get.find<SettingsService>();
    return Obx(() {
      final lang = AppLocales.byCode(s.language.value).nativeName;
      final mode = s.themeMode.value;
      final modeName = switch (mode) {
        ThemeMode.light => 'Light'.tr,
        ThemeMode.dark => 'Dark'.tr,
        ThemeMode.system => 'System'.tr,
      };
      final quran = AppFontChoices.quranBy(s.quranFont.value).displayLabel;
      final tr = QuranLanguages.byCode(s.translationLang.value);
      Widget modeButton(ThemeMode m, IconData icon, String tip, String key) {
        final on = m == mode;
        return Expanded(
          child: Tooltip(
            message: tip,
            child: Material(
              key: Key(key),
              color: on ? Rd.tint(context) : Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: on ? AppColors.accent : Rd.line(context),
                  width: on ? 1.4 : 1,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => s.setThemeMode(m),
                child: SizedBox(
                  height: 38,
                  child: Icon(icon, size: 20, color: Rd.ink(context)),
                ),
              ),
            ),
          ),
        );
      }

      final appearance = _Tile(
        key: const Key('theme-mode'),
        label: 'Appearance'.tr,
        value: modeName,
        bottom: Row(
          children: [
            modeButton(
              ThemeMode.light,
              Icons.light_mode_rounded,
              'Light'.tr,
              'theme-light',
            ),
            const SizedBox(width: 6),
            modeButton(
              ThemeMode.dark,
              Icons.dark_mode_rounded,
              'Dark'.tr,
              'theme-dark',
            ),
            const SizedBox(width: 6),
            modeButton(
              ThemeMode.system,
              Icons.brightness_auto_rounded,
              'System'.tr,
              'theme-system',
            ),
          ],
        ),
      );
      return LayoutBuilder(
        builder: (context, box) {
          final w = (box.maxWidth - 12) / 2;
          Widget sized(Widget c) => SizedBox(width: w, height: 132, child: c);
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              sized(
                _Tile(
                  key: const Key('settings-language'),
                  icon: Icons.language_rounded,
                  label: 'Language'.tr,
                  value: lang,
                  onTap: () =>
                      _sheet(context, 'Language'.tr, const _LanguagePicker()),
                ),
              ),
              sized(appearance),
              sized(
                _Tile(
                  key: const Key('open-typography'),
                  icon: Icons.text_fields_rounded,
                  label: 'Arabic font'.tr,
                  value: quran,
                  onTap: () => Get.to(() => const TypographyPage()),
                ),
              ),
              sized(
                _Tile(
                  key: const Key('settings-translation'),
                  icon: Icons.translate_rounded,
                  label: 'Translation'.tr,
                  value: tr.translator,
                  onTap: () => _sheet(
                    context,
                    'Quran translation'.tr,
                    const _TranslationPicker(),
                  ),
                ),
              ),
            ],
          );
        },
      );
    });
  }
}

Future<void> _sheet(BuildContext context, String title, Widget child) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Rd.bg(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (context, scroll) => ListView(
          controller: scroll,
          padding: EdgeInsets.fromLTRB(
            18,
            8,
            18,
            24 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            RdSectionHeader(
              title,
              padding: const EdgeInsets.fromLTRB(2, 12, 2, 12),
            ),
            child,
          ],
        ),
      ),
    );

class _LanguagePicker extends StatelessWidget {
  const _LanguagePicker();

  @override
  Widget build(BuildContext context) {
    final s = Get.find<SettingsService>();
    return Obx(
      () => LanguageSelector(
        selected: s.language.value,
        onChanged: s.setLanguage,
      ),
    );
  }
}

class _TranslationPicker extends StatelessWidget {
  const _TranslationPicker();

  @override
  Widget build(BuildContext context) {
    final s = Get.find<SettingsService>();
    return Obx(() {
      final current = QuranLanguages.byCode(s.translationLang.value).code;
      return Column(
        key: const Key('quran-translation'),
        children: [
          for (final lang in QuranLanguages.all)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(lang.label, style: Rd.title(context)),
              subtitle: Text(lang.translator, style: Rd.body(context)),
              trailing: lang.code == current
                  ? const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.accent,
                    )
                  : null,
              onTap: () {
                s.setTranslationLang(lang.code);
                Get.back<void>();
              },
            ),
        ],
      );
    });
  }
}

/// AI guide, Rate app and Share as dashed tiles.
class _ActionTiles extends StatelessWidget {
  const _ActionTiles();

  static Future<void> rateApp() async {
    final market = Uri.parse('market://details?id=com.al_thaqalayn');
    try {
      if (await launchUrl(market, mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (_) {}
    try {
      await launchUrl(
        Uri.parse(AppInfo.downloadUrl),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    Widget tile(
      IconData icon,
      String title,
      String sub,
      VoidCallback onTap,
      String key,
    ) => Expanded(
      child: RdCard(
        key: Key(key),
        dashed: true,
        radius: 20,
        color: Colors.transparent,
        borderColor: AppColors.accent.withValues(alpha: 0.45),
        padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.goldDeep, size: 22),
            const SizedBox(height: 10),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Rd.title(context, size: 14),
            ),
            Text(
              sub,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Rd.body(context, size: 11.5),
            ),
          ],
        ),
      ),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        tile(
          Icons.auto_awesome_rounded,
          'AI guide'.tr,
          'Your Groq key'.tr,
          () => _sheet(context, 'AI guide'.tr, const _AiSection()),
          'settings-ai',
        ),
        const SizedBox(width: 10),
        tile(
          Icons.star_rounded,
          'Rate app'.tr,
          'Play Store'.tr,
          rateApp,
          'settings-rate',
        ),
        const SizedBox(width: 10),
        tile(
          Icons.share_rounded,
          'Share'.tr,
          'With family'.tr,
          shareApp,
          'settings-share',
        ),
      ],
    );
  }
}

/// Keeps the settings column at a readable width on tablets.
double _sidePadding(BuildContext context) {
  final w = MediaQuery.sizeOf(context).width;
  return w > 720 ? (w - 680) / 2 : 16;
}

/// Heading of a group of several setting cards (Notifications, Prayer
/// times, Location).
class SettingsGroupHeader extends StatelessWidget {
  const SettingsGroupHeader(this.text, this.icon, {super.key});
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 30, 4, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: theme.colorScheme.tertiary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  text,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            height: 1,
            color: theme.colorScheme.tertiary.withValues(alpha: 0.35),
          ),
        ],
      ),
    );
  }
}

class _ReadingSection extends StatelessWidget {
  const _ReadingSection();

  @override
  Widget build(BuildContext context) {
    final s = Get.find<SettingsService>();
    final theme = Theme.of(context);
    return SectionCard(
      title: 'Quran & dua reading'.tr,
      icon: Icons.menu_book_outlined,
      children: [
        Obx(
          () => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SwitchListTile.adaptive(
                title: Text('Show translation'.tr),
                subtitle: Text('Under the Arabic text'.tr),
                value: s.showTranslation.value,
                onChanged: s.setShowTranslation,
              ),
              SwitchListTile.adaptive(
                title: Text('Show transliteration'.tr),
                value: s.showTransliteration.value,
                onChanged: s.setShowTransliteration,
              ),
              const Divider(indent: 16, endIndent: 16),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(
                  'Duas, ziyarat and library'.tr,
                  style: theme.textTheme.labelLarge,
                ),
              ),
              SwitchListTile.adaptive(
                title: Text('Arabic text'.tr),
                value: s.showArabic.value,
                onChanged: s.setShowArabic,
              ),
              SwitchListTile.adaptive(
                title: Text('English translation'.tr),
                value: s.showEnglishTr,
                onChanged: (v) =>
                    s.setTranslations(english: v, urdu: s.showUrduTr),
              ),
              SwitchListTile.adaptive(
                title: Text('Urdu translation'.tr),
                value: s.showUrduTr,
                onChanged: (v) =>
                    s.setTranslations(english: s.showEnglishTr, urdu: v),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HijriSection extends StatelessWidget {
  const _HijriSection();

  @override
  Widget build(BuildContext context) {
    final s = Get.find<SettingsService>();
    final theme = Theme.of(context);
    return SectionCard(
      title: 'Hijri date adjustment (moon sighting)'.tr,
      icon: Icons.nightlight_round,
      padding: const EdgeInsets.all(12),
      children: [
        Text(
          'Shift the calculated Hijri date to match the moon sighting in your region.'
              .tr,
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 10),
        Obx(() {
          final adj = s.hijriAdjustment.value;
          final today = HijriUtils.fromGregorian(
            DateTime.now(),
            adjustment: adj,
          );
          Widget step(IconData icon, String tip, int to, String key) =>
              IconButton(
                key: Key(key),
                tooltip: tip,
                visualDensity: VisualDensity.compact,
                onPressed: to < -2 || to > 2
                    ? null
                    : () => s.setHijriAdjustment(to),
                icon: Icon(icon, size: 20),
              );
          return Row(
            children: [
              Expanded(
                child: Text(
                  'Today: @date'.trParams({
                    'date': HijriUtils.formatEnglish(today),
                  }),
                  key: const Key('hijri-preview'),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Rd.line(context)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    step(
                      Icons.remove_rounded,
                      'Earlier'.tr,
                      adj - 1,
                      'hijri-minus',
                    ),
                    SizedBox(
                      width: 28,
                      child: Text(
                        adj > 0 ? '+$adj' : '$adj',
                        key: const Key('hijri-adjustment'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    step(Icons.add_rounded, 'Later'.tr, adj + 1, 'hijri-plus'),
                  ],
                ),
              ),
            ],
          );
        }),
      ],
    );
  }
}

/// v1.3.1: opens the introduction again (it never asks for permissions;
/// those stay in the Notifications and Location settings above).
class _IntroSection extends StatelessWidget {
  const _IntroSection();

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Introduction'.tr,
      icon: Icons.auto_awesome_outlined,
      children: [
        ListTile(
          key: const Key('open-introduction'),
          leading: const Icon(Icons.slideshow_rounded),
          title: Text('View introduction again'.tr),
          subtitle: Text('A short tour of what the app offers.'.tr),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () =>
              Get.toNamed(AppRoutes.onboarding, arguments: {'replay': true}),
        ),
      ],
    );
  }
}

/// v1.2.0: the AI guide uses the reader's own free Groq API key. No key is
/// built into the public APK; the key is kept only on this device.
class _AiSection extends StatefulWidget {
  const _AiSection();

  @override
  State<_AiSection> createState() => _AiSectionState();
}

class _AiSectionState extends State<_AiSection> {
  final _controller = TextEditingController();
  bool _hasKey = false;

  @override
  void initState() {
    super.initState();
    _hasKey = GroqService.to.savedKey.isNotEmpty;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final key = _controller.text.trim();
    if (key.isEmpty) return;
    await GroqService.to.saveKey(key);
    _controller.clear();
    setState(() => _hasKey = true);
    Get.snackbar('AI guide'.tr, 'Groq API key saved on this device.'.tr);
  }

  Future<void> _remove() async {
    await GroqService.to.saveKey('');
    setState(() => _hasKey = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SectionCard(
      title: 'AI guide'.tr,
      icon: Icons.auto_awesome_rounded,
      padding: const EdgeInsets.all(12),
      children: [
        Text(
          _hasKey
              ? 'A Groq API key is saved on this device.'.tr
              : 'Add your own free Groq API key to use the AI guide. It is stored only on this device.'
                    .tr,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        TextField(
          key: const Key('groq-key-field'),
          controller: _controller,
          obscureText: true,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(
            labelText: 'Groq API key'.tr,
            hintText: GroqService.keyHint,
            border: const OutlineInputBorder(),
          ),
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: 8),
        // Wraps onto a second line on narrow screens / long translations.
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton(onPressed: _save, child: Text('Save key'.tr)),
            if (_hasKey)
              TextButton(onPressed: _remove, child: Text('Remove key'.tr)),
            TextButton(
              onPressed: () => Get.toNamed(AppRoutes.aiChat),
              child: Text('Open AI guide'.tr),
            ),
          ],
        ),
        Text(
          'Get a free key at console.groq.com/keys'.tr,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}
