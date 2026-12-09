import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../core/i18n/app_locales.dart';
import '../../core/i18n/l10n.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/onboarding_service.dart';
import '../../core/services/settings_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_backdrop.dart';
import '../../core/widgets/brand_mark.dart';
import '../prayer/location_service.dart';
import '../prayer/prayer_service.dart';
import 'onboarding_art.dart';

/// One page of the introduction (English keys; Urdu in urdu_v131.dart).
class OnboardingSlide {
  const OnboardingSlide(this.art, this.title, this.body);
  final OnboardingArt art;
  final String title;
  final String body;
}

/// v1.3.0 (v4 UI): the interactive pages of the introduction.
enum OnboardingAction { none, language, location, notifications }

extension on OnboardingArt {
  OnboardingAction get action => switch (this) {
    OnboardingArt.language => OnboardingAction.language,
    OnboardingArt.prayer => OnboardingAction.location,
    OnboardingArt.alerts => OnboardingAction.notifications,
    _ => OnboardingAction.none,
  };
}

/// v1.3.1: the introduction shown once on a new install (never after an
/// upgrade); the decision and flag live in OnboardingService.
/// v1.3.0 (v4 UI): eight pages in the Home look: welcome, a picker of the
/// 11 interface languages, features, then a location page and a
/// notifications page that explain why before offering the permission
/// (optional: "Not now" / Next always continue). Right-to-left for
/// ur / ar / fa.
/// Settings > Introduction opens it again with `{'replay': true}`.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  static const slides = [
    OnboardingSlide(
      OnboardingArt.welcome,
      'Welcome to @app',
      '@app: the Holy Quran with 15 translations, duas, ziyarat, prayer times, Qibla and the Islamic calendar for Shia Muslims, in 11 languages.',
    ),
    OnboardingSlide(
      OnboardingArt.language,
      'Choose your language',
      'Pick the language for menus and buttons. You can change it any time in Settings.',
    ),
    OnboardingSlide(
      OnboardingArt.quran,
      'The Holy Quran',
      'Read the Quran in clear Arabic script with English and Urdu translations, bookmarks, search and para (juz) navigation, and continue where you left off.',
    ),
    OnboardingSlide(
      OnboardingArt.duas,
      'Shia duas & ziyarat',
      'Duas and ziyarat from Mafatih al-Jinan and Sahifa Sajjadiya with their translations, your favourites, and duas arranged by each Masoom (a.s.).',
    ),
    OnboardingSlide(
      OnboardingArt.amal,
      "A'mal & Islamic calendar",
      "The a'mal of every month and the Shia calendar of births, martyrdoms and holy nights, with today's Hijri date.",
    ),
    OnboardingSlide(
      OnboardingArt.prayer,
      'Prayer times for your city',
      'For accurate prayer times and the Qibla the app uses your location on this phone only; it is never sent anywhere. Allow location now, or choose your city later in Settings.',
    ),
    OnboardingSlide(
      OnboardingArt.qibla,
      'Qibla & Tasbeeh',
      "Find the Qibla with your phone's compass, and keep count of your dhikr with the tasbeeh counter, including the Tasbih of Sayyida Fatima (s.a.).",
    ),
    OnboardingSlide(
      OnboardingArt.alerts,
      'Stay on time',
      'Get a gentle alert or the adhan at each prayer, and reminders of holy days and nights. Each one can be switched on or off in Settings.',
    ),
  ];

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _pages = PageController();
  int _index = 0;

  bool get _replay {
    final a = Get.arguments;
    return a is Map && a['replay'] == true;
  }

  bool get _last => _index == OnboardingPage.slides.length - 1;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (Get.isRegistered<OnboardingService>()) {
      await Get.find<OnboardingService>().markCompleted();
    }
    if (_replay) {
      Get.back();
    } else {
      Get.offAllNamed(AppRoutes.home);
    }
  }

  void _goTo(int i) => _pages.animateToPage(
    i,
    duration: const Duration(milliseconds: 320),
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final total = OnboardingPage.slides.length;
    return PopScope(
      // Back goes to the previous page; on the first page it leaves.
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _index > 0) _goTo(_index - 1);
      },
      child: Scaffold(
        key: const Key('onboarding'),
        body: AppBackdrop(
          child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 8, 0),
                child: Row(
                  children: [
                    const AppMark(size: 30),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        L10n.appName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: dark ? AppColors.goldLight : AppColors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const Spacer(),
                    AnimatedOpacity(
                      opacity: _last ? 0 : 1,
                      duration: const Duration(milliseconds: 200),
                      child: TextButton(
                        key: const Key('onboarding-skip'),
                        onPressed: _last ? null : _finish,
                        child: Text('Skip'.tr),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  key: const Key('onboarding-pages'),
                  controller: _pages,
                  itemCount: total,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) =>
                      _SlideView(OnboardingPage.slides[i], dark: dark),
                ),
              ),
              _Dots(
                count: total,
                index: _index,
                onTap: _goTo,
                label: 'Page @n of @total'.trParams({
                  'n': '${_index + 1}',
                  'total': '$total',
                }),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: Key(_last ? 'onboarding-start' : 'onboarding-next'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    onPressed: _last ? _finish : () => _goTo(_index + 1),
                    child: Text(_last ? 'Get Started'.tr : 'Next'.tr),
                  ),
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

class _SlideView extends StatelessWidget {
  const _SlideView(this.slide, {required this.dark});
  final OnboardingSlide slide;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final app = {'app': L10n.appName};
    return LayoutBuilder(
      builder: (context, box) {
        final art = (box.maxHeight * 0.46).clamp(120.0, 280.0).toDouble();
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox.square(
                  dimension: art,
                  child: CustomPaint(
                    painter: OnboardingArtPainter(slide.art, dark: dark),
                    child: switch (slide.art) {
                      OnboardingArt.welcome => Center(
                        child: AppMark(size: art * 0.62),
                      ),
                      OnboardingArt.language => Center(
                        child: Icon(
                          Icons.translate_rounded,
                          size: art * 0.42,
                          color: dark ? AppColors.goldLight : AppColors.primary,
                        ),
                      ),
                      _ => null,
                    },
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  slide.title.trParams(app),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: dark ? AppColors.goldLight : AppColors.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                const _GoldRule(),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Text(
                    slide.body.trParams(app),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                switch (slide.art.action) {
                  OnboardingAction.language => const _LanguageGrid(),
                  OnboardingAction.location => const _LocationAction(),
                  OnboardingAction.notifications =>
                    const _NotificationAction(),
                  OnboardingAction.none => const SizedBox.shrink(),
                },
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Short gold hairline with a diamond, under each page title.
class _GoldRule extends StatelessWidget {
  const _GoldRule();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 1.2,
          decoration: const BoxDecoration(gradient: AppColors.goldSheen),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Transform.rotate(
            angle: 0.785398,
            child: Container(width: 7, height: 7, color: AppColors.accent),
          ),
        ),
        Container(
          width: 36,
          height: 1.2,
          decoration: const BoxDecoration(gradient: AppColors.goldSheen),
        ),
      ],
    );
  }
}

/// The 11 interface languages, each written in its own script. Choosing
/// one switches the app at once (direction included).
class _LanguageGrid extends StatelessWidget {
  const _LanguageGrid();

  @override
  Widget build(BuildContext context) {
    final settings = Get.find<SettingsService>();
    final theme = Theme.of(context);
    return Obx(() {
      final current = settings.language.value;
      return Wrap(
        key: const Key('onboarding-languages'),
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final l in AppLocales.languages)
            ChoiceChip(
              key: Key('onboarding-lang-${l.code}'),
              selected: l.code == current,
              showCheckmark: false,
              avatar: l.code == current
                  ? const Icon(Icons.check_circle_rounded, size: 18)
                  : null,
              label: Text(
                l.nativeName,
                textDirection: l.rtl ? TextDirection.rtl : TextDirection.ltr,
                style: TextStyle(
                  fontFamily: l.rtl ? 'NotoNaskhArabic' : null,
                  fontWeight: l.code == current
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: l.code == current
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface,
                ),
              ),
              onSelected: (_) => settings.setLanguage(l.code),
            ),
        ],
      );
    });
  }
}

/// Explains, then offers, the location permission (prayer times, Qibla).
class _LocationAction extends StatefulWidget {
  const _LocationAction();

  @override
  State<_LocationAction> createState() => _LocationActionState();
}

class _LocationActionState extends State<_LocationAction> {
  LocateResult? _result;
  bool _busy = false;

  Future<void> _allow() async {
    if (_busy) return;
    setState(() => _busy = true);
    LocateResult r = LocateResult.failed;
    try {
      if (Get.isRegistered<PrayerService>()) {
        r = await Get.find<PrayerService>().runSetup();
      } else if (Get.isRegistered<LocationService>()) {
        r = await Get.find<LocationService>().detect();
      }
    } catch (_) {}
    if (mounted) {
      setState(() {
        _busy = false;
        _result = r;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final r = _result;
    if (r == LocateResult.ok) {
      final label = Get.isRegistered<LocationService>()
          ? L10n.place(Get.find<LocationService>().label.value)
          : '';
      return _StatusLine(
        icon: Icons.check_circle_rounded,
        color: AppColors.success,
        text: 'Location set: @city'.trParams({'city': label}),
      );
    }
    return Column(
      children: [
        OutlinedButton.icon(
          key: const Key('onboarding-allow-location'),
          onPressed: _busy ? null : _allow,
          icon: _busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.my_location_rounded),
          label: Text('Allow location'.tr),
        ),
        if (r != null) ...[
          const SizedBox(height: 8),
          _StatusLine(
            icon: Icons.info_outline_rounded,
            color: theme.colorScheme.onSurfaceVariant,
            text: 'Location was not allowed. You can choose your city in Settings.'
                .tr,
          ),
        ],
      ],
    );
  }
}

/// Explains, then offers, the notification permission (adhan, reminders).
class _NotificationAction extends StatefulWidget {
  const _NotificationAction();

  @override
  State<_NotificationAction> createState() => _NotificationActionState();
}

class _NotificationActionState extends State<_NotificationAction> {
  bool _allowed = false;
  bool _busy = false;

  Future<void> _allow() async {
    if (_busy) return;
    setState(() => _busy = true);
    var ok = false;
    try {
      if (Get.isRegistered<NotificationService>()) {
        ok = await Get.find<NotificationService>()
            .requestNotificationPermission();
      }
    } catch (_) {}
    if (mounted) {
      setState(() {
        _busy = false;
        _allowed = ok;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_allowed) {
      return _StatusLine(
        icon: Icons.notifications_active_rounded,
        color: AppColors.success,
        text: 'Notifications allowed'.tr,
      );
    }
    return OutlinedButton.icon(
      key: const Key('onboarding-allow-notifications'),
      onPressed: _busy ? null : _allow,
      icon: const Icon(Icons.notifications_active_outlined),
      label: Text('Allow notifications'.tr),
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({
    required this.icon,
    required this.color,
    required this.text,
  });
  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({
    required this.count,
    required this.index,
    required this.onTap,
    required this.label,
  });
  final int count;
  final int index;
  final ValueChanged<int> onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: label,
      container: true,
      child: Row(
        key: const Key('onboarding-dots'),
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            GestureDetector(
              onTap: () => onTap(i),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                child: AnimatedContainer(
                  key: Key('onboarding-dot-$i${i == index ? '-active' : ''}'),
                  duration: const Duration(milliseconds: 220),
                  width: i == index ? 22 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: i == index
                        ? theme.colorScheme.primary
                        : AppColors.accent.withValues(alpha: 0.45),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
