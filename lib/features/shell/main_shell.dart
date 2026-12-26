import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/mihrab_kit.dart';
import '../../first/ad_manager/controller_ads.dart';
import '../duas/presentation/pages/duas_home_page.dart';
import '../home/presentation/pages/home_page.dart';
import '../prayer/qibla_page.dart';
import '../quran/presentation/pages/surah_list_page.dart';
import '../settings/settings_page.dart';

/// The five places of the floating dock.
enum ShellTab { home, duas, quran, qibla, more }

/// v1.5.0: which dock tab is open. Registered by [MainShell].
class ShellController extends GetxController {
  static ShellController? get maybe =>
      Get.isRegistered<ShellController>() ? Get.find<ShellController>() : null;

  final Rx<ShellTab> tab = ShellTab.home.obs;

  /// Tabs built so far (kept alive afterwards, except Qibla whose compass
  /// sensors only run while it is shown).
  final Set<ShellTab> visited = {ShellTab.home};

  /// Opens [t]. A dock tap counts towards FIRST's every-3rd-tap
  /// interstitial, like the Home buttons that opened these screens before.
  void select(ShellTab t, {bool countTap = true}) {
    if (t == tab.value) return;
    if (countTap && Get.isRegistered<InterAdController>()) {
      Get.find<InterAdController>().onTapped();
    }
    visited.add(t);
    tab.value = t;
  }
}

/// Home route: the five main screens under the floating arched dock.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  /// Height of the dock bar and how far the Quran arch rises above it.
  static const double dockHeight = 64;
  static const double archRise = 22;
  static const double dockGap = 8;

  /// Bottom space a tab page gets so nothing (banner, list end) sits under
  /// the dock or its arch: the dock, its arch, its gap and the system
  /// navigation / gesture bar.
  static double clearance(BuildContext context) =>
      dockHeight +
      archRise +
      dockGap +
      6 +
      MediaQuery.viewPaddingOf(context).bottom;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late final ShellController c;

  @override
  void initState() {
    super.initState();
    c = Get.put(ShellController());
  }

  @override
  void dispose() {
    Get.delete<ShellController>();
    super.dispose();
  }

  Widget _page(ShellTab t) => switch (t) {
    ShellTab.home => const HomePage(),
    ShellTab.duas => const DuasHomePage(),
    ShellTab.quran => const SurahListPage(),
    ShellTab.qibla => const QiblaPage(),
    ShellTab.more => const SettingsPage(),
  };

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final clear = MainShell.clearance(context);
    // Pages lay out as if the dock were part of the system's bottom inset:
    // SafeArea / banners stop above it.
    final inner = mq.copyWith(
      padding: mq.padding.copyWith(bottom: clear),
      viewPadding: mq.viewPadding.copyWith(bottom: clear),
    );
    return Obx(() {
      final current = c.tab.value;
      return PopScope(
        canPop: current == ShellTab.home,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) c.select(ShellTab.home, countTap: false);
        },
        child: Scaffold(
          backgroundColor: Rd.bg(context),
          body: Stack(
            children: [
              Positioned.fill(
                child: MediaQuery(
                  data: inner,
                  child: Stack(
                    children: [
                      for (final t in ShellTab.values)
                        if (t == current ||
                            (t != ShellTab.qibla && c.visited.contains(t)))
                          Offstage(
                            offstage: t != current,
                            child: TickerMode(
                              enabled: t == current,
                              child: KeyedSubtree(
                                key: ValueKey('shell-page-${t.name}'),
                                child: t == ShellTab.qibla
                                    ? Padding(
                                        padding: EdgeInsets.only(bottom: clear),
                                        child: MediaQuery(
                                          data: mq,
                                          child: _page(t),
                                        ),
                                      )
                                    : _page(t),
                              ),
                            ),
                          ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 14,
                right: 14,
                bottom: MainShell.dockGap + mq.viewPadding.bottom,
                child: _Dock(current: current, onSelect: c.select),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _Dock extends StatelessWidget {
  const _Dock({required this.current, required this.onSelect});
  final ShellTab current;
  final void Function(ShellTab) onSelect;

  @override
  Widget build(BuildContext context) {
    Widget item(ShellTab t, IconData icon, IconData active, String label) {
      final on = t == current;
      final color = on
          ? AppColors.goldLight
          : AppColors.sand.withValues(alpha: 0.8);
      return Expanded(
        child: Semantics(
          selected: on,
          button: true,
          label: label,
          excludeSemantics: true,
          child: InkResponse(
            key: Key('dock-${t.name}'),
            onTap: () => onSelect(t),
            radius: 36,
            child: SizedBox(
              height: MainShell.dockHeight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(on ? active : icon, color: color, size: 23),
                  const SizedBox(height: 3),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.fade,
                    softWrap: false,
                    style: TextStyle(
                      color: color,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: on ? AppColors.accent : Colors.transparent,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final quranOn = current == ShellTab.quran;
    return SizedBox(
      height: MainShell.dockHeight + MainShell.archRise,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: MainShell.dockHeight,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.midnight,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.midnight.withValues(alpha: 0.45),
                    blurRadius: 24,
                    spreadRadius: -6,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  item(
                    ShellTab.home,
                    Icons.home_outlined,
                    Icons.home_rounded,
                    'Home'.tr,
                  ),
                  item(
                    ShellTab.duas,
                    Icons.volunteer_activism_outlined,
                    Icons.volunteer_activism_rounded,
                    'Duas'.tr,
                  ),
                  const SizedBox(width: 84),
                  item(
                    ShellTab.qibla,
                    Icons.explore_outlined,
                    Icons.explore_rounded,
                    'Qibla'.tr,
                  ),
                  item(
                    ShellTab.more,
                    Icons.grid_view_outlined,
                    Icons.grid_view_rounded,
                    'More'.tr,
                  ),
                ],
              ),
            ),
          ),
          // The raised gold Quran arch.
          Positioned(
            bottom: 0,
            width: 70,
            height: MainShell.dockHeight + MainShell.archRise - 4,
            child: Semantics(
              selected: quranOn,
              button: true,
              label: 'Quran'.tr,
              excludeSemantics: true,
              child: GestureDetector(
                key: const Key('dock-quran'),
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(ShellTab.quran),
                child: CustomPaint(
                  painter: _ArchPainter(active: quranOn),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Icon(
                        Icons.menu_book_rounded,
                        color: AppColors.midnight,
                        size: 26,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Quran'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.fade,
                        softWrap: false,
                        style: const TextStyle(
                          color: AppColors.midnight,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArchPainter extends CustomPainter {
  _ArchPainter({required this.active});
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final p = mihrabPath(size, shoulder: 0.42);
    canvas.drawShadow(p, AppColors.midnight, 6, false);
    canvas.drawPath(
      p,
      Paint()
        ..color = active
            ? AppColors.accent
            : AppColors.accent.withValues(alpha: 0.92),
    );
    canvas.drawPath(
      mihrabPath(size, shoulder: 0.42, inset: 5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = AppColors.midnight.withValues(alpha: 0.5),
    );
  }

  @override
  bool shouldRepaint(covariant _ArchPainter old) => old.active != active;
}
