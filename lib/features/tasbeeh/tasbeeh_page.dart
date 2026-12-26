import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/services/settings_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/widgets/app_backdrop.dart';
import '../../core/widgets/islamic_pattern.dart';
import '../../core/widgets/mihrab_kit.dart';
import '../../core/widgets/ui_kit.dart';
import 'tasbeeh_controller.dart';
import '../../core/utils/script_text.dart';

TasbeehController _controller() => Get.isRegistered<TasbeehController>()
    ? Get.find<TasbeehController>()
    : Get.put(TasbeehController(), permanent: true);

String _targetLabel(int t) => t == 0 ? '∞' : '$t';

/// Digital tasbeeh: presets, auto-advancing Tasbih of Fatima (a), custom
/// dhikr, undo, history and a distraction-free mode.
class TasbeehPage extends StatelessWidget {
  const TasbeehPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = _controller();
    return Scaffold(
      backgroundColor: Rd.bg(context),
      body: AppBackdrop(
        child: SafeArea(
          bottom: false,
          child: Obx(() {
            final p = c.preset;
            final d = c.dhikr;
            final urdu = Get.find<SettingsService>().isUrdu;
            return LayoutBuilder(
              builder: (context, box) {
                // v1.5.2: compact. The counter takes the height left after
                // the header, chips, dhikr panel, steps, controls and stats,
                // so the whole main screen fits on a 360×640 phone without
                // scrolling; at large text the page scrolls instead.
                final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
                final fixed =
                    (p.multiStep ? 380.0 : 364.0) +
                    (scale - 1) * 260 +
                    (urdu ? 22 : 0) +
                    (d.arabic.isEmpty ? -14 : 0);
                final counter = ((box.maxHeight - fixed) / 1.14).clamp(
                  150.0,
                  230.0,
                );
                return ListView(
                  padding: EdgeInsets.only(
                    bottom: Rd.scrollBottom(context) + 8,
                  ),
                  children: [
                    RdPageHeader(
                      compact: true,
                      title: 'Tasbeeh'.tr,
                      arabic: 'التَّسْبِيح',
                      actions: [
                        RdRoundButton(
                          icon: Icons.insights_rounded,
                          tooltip: 'History'.tr,
                          onPressed: () => _showHistory(context, c),
                        ),
                        RdRoundButton(
                          icon: Icons.fullscreen_rounded,
                          tooltip: 'Focus mode'.tr,
                          onPressed: () => Get.to(
                            () => const TasbeehFocusPage(),
                            fullscreenDialog: true,
                          ),
                        ),
                        _MenuButton(c: c),
                      ],
                    ),
                    const SizedBox(height: 2),
                    _PresetChips(c: c),
                    const SizedBox(height: 6),
                    _DhikrPanel(preset: p, dhikr: d, urdu: urdu),
                    const SizedBox(height: 8),
                    if (p.multiStep)
                      _Steps(c: c)
                    else
                      SizedBox(
                        height: 34,
                        child: Center(
                          child: Wrap(
                            spacing: 6,
                            alignment: WrapAlignment.center,
                            children: [
                              for (final t in TasbeehPresets.targets)
                                _RdChoiceChip(
                                  label: _targetLabel(t),
                                  selected: c.target == t,
                                  onSelected: () => c.setTarget(t),
                                ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 6),
                    Center(child: TasbeehCounter(size: counter)),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _PillButton(
                            icon: Icons.undo_rounded,
                            label: 'Undo'.tr,
                            onPressed: c.canUndo.value ? c.undo : null,
                          ),
                          _PillButton(
                            icon: Icons.restart_alt_rounded,
                            label: 'Reset'.tr,
                            onPressed: () => _confirmReset(c),
                          ),
                          _PillButton(
                            key: const Key('tasbeeh-sound'),
                            icon: c.sound.value
                                ? Icons.volume_up_rounded
                                : Icons.volume_off_rounded,
                            label: c.sound.value
                                ? 'Turn sound off'.tr
                                : 'Turn sound on'.tr,
                            compact: true,
                            onPressed: () => c.setSound(!c.sound.value),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          _Stat(
                            key: const Key('tasbeeh-today'),
                            label: 'Today'.tr,
                            value: '${c.todayCount}',
                            highlight: true,
                          ),
                          const SizedBox(width: 8),
                          _Stat(
                            label: 'Rounds today'.tr,
                            value: '${c.todayRounds}',
                          ),
                          const SizedBox(width: 8),
                          _Stat(
                            label: 'Lifetime count'.tr,
                            value: '${c.total.value}',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    _CustomList(c: c),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        'Tip: long-press a custom tasbeeh to delete it.'.tr,
                        textAlign: TextAlign.center,
                        style: Rd.body(context, size: 12),
                      ),
                    ),
                  ],
                );
              },
            );
          }),
        ),
      ),
    );
  }

  static void _confirmReset(TasbeehController c) {
    if (c.count.value == 0 && c.step.value == 0) return;
    Get.dialog(
      AlertDialog(
        title: Text('Reset counter?'.tr),
        content: Text('The counter goes back to zero. You can undo this.'.tr),
        actions: [
          TextButton(onPressed: Get.back, child: Text('Cancel'.tr)),
          FilledButton(
            onPressed: () {
              c.reset();
              Get.back();
            },
            child: Text('Reset'.tr),
          ),
        ],
      ),
    );
  }

  static void _confirmDelete(TasbeehController c, TasbeehPreset p) {
    Get.dialog(
      AlertDialog(
        title: Text('Delete "@name"?'.trParams({'name': p.name})),
        actions: [
          TextButton(onPressed: Get.back, child: Text('Cancel'.tr)),
          FilledButton(
            onPressed: () {
              c.deleteCustom(p.id);
              Get.back();
            },
            child: Text('Delete'.tr),
          ),
        ],
      ),
    );
  }

  static void _showCustomDialog(TasbeehController c) {
    final name = TextEditingController();
    final arabic = TextEditingController();
    final target = 100.obs;
    var saving = false;
    Get.dialog(
      AlertDialog(
        title: Text('Create custom tasbeeh'.tr),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: InputDecoration(labelText: 'Name'.tr),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: arabic,
                textDirection: TextDirection.rtl,
                decoration: InputDecoration(
                  labelText: 'Arabic text (optional)'.tr,
                ),
              ),
              const SizedBox(height: 12),
              Text('Target'.tr),
              Obx(
                () => Wrap(
                  spacing: 6,
                  children: [
                    for (final t in TasbeehPresets.targets)
                      ChoiceChip(
                        label: Text(_targetLabel(t)),
                        selected: target.value == t,
                        onSelected: (_) => target.value = t,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: Get.back, child: Text('Cancel'.tr)),
          FilledButton(
            onPressed: () async {
              if (name.text.trim().isEmpty && arabic.text.trim().isEmpty) {
                return;
              }
              // v1.4.0 (from SECOND v1.7.0): saved once (double taps
              // ignored), then the dialog closes.
              if (saving) return;
              saving = true;
              await c.addCustom(
                name.text.trim().isEmpty ? arabic.text : name.text,
                arabic.text,
                target.value,
              );
              Get.back();
            },
            child: Text('Save'.tr),
          ),
        ],
      ),
    );
  }

  static void _showHistory(BuildContext context, TasbeehController c) {
    final theme = Theme.of(context);
    final days = c.lastDays(14);
    final maxV = days.fold<int>(1, (a, e) => e.$2 > a ? e.$2 : a);
    final week = days.skip(7).fold<int>(0, (a, e) => a + e.$2);
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        decoration: BoxDecoration(
          color: Rd.bg(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        // Scrolls when a large system text size makes it taller than the
        // sheet allows.
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Dhikr history'.tr, style: Rd.display(context, size: 21)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _Stat(label: 'Today'.tr, value: '${c.todayCount}'),
                    const SizedBox(width: 10),
                    _Stat(label: 'Last 7 days'.tr, value: '$week'),
                    const SizedBox(width: 10),
                    _Stat(
                      label: 'Lifetime count'.tr,
                      value: '${c.total.value}',
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 120,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final (d, v) in days)
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (v > 0)
                                Text(
                                  '$v',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontSize: 9,
                                  ),
                                ),
                              Container(
                                height: 80 * v / maxV + 2,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: v > 0
                                      ? AppColors.accent
                                      : Rd.line(context),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${d.day}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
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

/// Tasbih of Zahra (s): the three phrases as small arches, the current one
/// filled, finished ones ticked.
class _Steps extends StatelessWidget {
  const _Steps({required this.c});
  final TasbeehController c;

  @override
  Widget build(BuildContext context) {
    final p = c.preset;
    final dark = Rd.isDark(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          for (var i = 0; i < p.steps.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Builder(
                  builder: (context) {
                    final done = i < c.step.value || c.completed.value;
                    final now = i == c.step.value && !c.completed.value;
                    // v1.5.2: the current step's text uses the colour that
                    // reads on its fill. In the dark theme the fill is pale
                    // gold, so gold text on it was invisible.
                    final fg = now
                        ? (dark ? AppColors.midnight : AppColors.goldLight)
                        : Rd.ink(context);
                    return CustomPaint(
                      key: Key('tasbeeh-step-$i'),
                      painter: MihrabOutlinePainter(
                        color: done || now
                            ? AppColors.accent
                            : Rd.line(context),
                        fill: now
                            ? (dark
                                  ? AppColors.darkPrimary
                                  : AppColors.secondary)
                            : Rd.card(context),
                        shoulder: 0.32,
                        stroke: 1.4,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(4, 11, 4, 4),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              p.steps[i].arabic,
                              key: Key('tasbeeh-step-arabic-$i'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                fontFamily: AppFonts.arabic,
                                fontSize: 13,
                                height: 1.45,
                                color: fg,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (done && !now)
                                  Padding(
                                    padding: const EdgeInsetsDirectional.only(
                                      end: 3,
                                    ),
                                    child: Icon(
                                      Icons.check_rounded,
                                      size: 12,
                                      color: Rd.eyebrowColor(context),
                                    ),
                                  ),
                                Text(
                                  now
                                      ? '${c.count.value}/${p.steps[i].target}'
                                      : '${p.steps[i].target}',
                                  style: Rd.title(
                                    context,
                                    size: 12,
                                    color: done && !now
                                        ? Rd.eyebrowColor(context)
                                        : fg,
                                  ).copyWith(height: 1.1),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    super.key,
    required this.label,
    required this.value,
    this.highlight = false,
  });
  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: RdCard(
        radius: 14,
        color: highlight ? Rd.tint(context) : null,
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                maxLines: 1,
                style: Rd.display(context, size: 17, height: 1.15),
              ),
            ),
            Text(
              Rd.caps(label),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Rd.eyebrow(
                context,
                size: 8.5,
              ).copyWith(letterSpacing: Rd.latinUi ? 0.6 : 0, height: 1.25),
            ),
          ],
        ),
      ),
    );
  }
}

/// A Material choice chip in the redesign's colours (espresso when
/// selected, gold hairline otherwise).
class _RdChoiceChip extends StatelessWidget {
  const _RdChoiceChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final dark = Rd.isDark(context);
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      labelPadding: const EdgeInsets.symmetric(horizontal: 6),
      onSelected: (_) => onSelected(),
      selectedColor: dark ? AppColors.darkPrimary : AppColors.secondary,
      backgroundColor: Rd.card(context),
      shape: StadiumBorder(
        side: BorderSide(
          color: selected
              ? Colors.transparent
              : AppColors.accent.withValues(alpha: 0.55),
        ),
      ),
      labelStyle: Rd.title(
        context,
        size: 13,
        color: selected
            ? (dark ? AppColors.midnight : AppColors.goldLight)
            : Rd.ink(context),
      ),
    );
  }
}

/// The preset choice chips (built-in and custom), scrolling sideways.
class _PresetChips extends StatelessWidget {
  const _PresetChips({required this.c});
  final TasbeehController c;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final x in c.presets)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: GestureDetector(
                onLongPress: x.custom
                    ? () => TasbeehPage._confirmDelete(c, x)
                    : null,
                child: _RdChoiceChip(
                  label: x.custom ? x.name : x.name.tr,
                  selected: c.presetId.value == x.id,
                  onSelected: () => c.select(x.id),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The phrase being counted, on an espresso panel: the preset's name, the
/// active Arabic phrase in light gold, then its transliteration and meaning.
/// v1.5.2: compact, keyed so tests can find the active dhikr, and the
/// preset's note sits behind an info icon instead of taking a line.
class _DhikrPanel extends StatelessWidget {
  const _DhikrPanel({
    required this.preset,
    required this.dhikr,
    required this.urdu,
  });
  final TasbeehPreset preset;
  final Dhikr dhikr;
  final bool urdu;

  @override
  Widget build(BuildContext context) {
    final p = preset;
    final d = dhikr;
    final name = p.custom ? p.name : p.name.tr;
    final translit =
        !urdu && d.transliteration.isNotEmpty && d.transliteration != p.name;
    final meaning = urdu ? d.urdu : d.english;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        key: const Key('tasbeeh-dhikr-panel'),
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: Rd.isDark(context)
              ? AppColors.headerGradientDark
              : AppColors.headerGradient,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.accent.withValues(alpha: 0.35)),
          boxShadow: AppShadows.raised(context),
        ),
        padding: const EdgeInsets.fromLTRB(14, 7, 14, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    Rd.caps(name),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Rd.eyebrow(
                      context,
                      size: 10,
                      color: AppColors.accent,
                    ),
                  ),
                ),
                if (p.note != null)
                  Tooltip(
                    message: p.note!.tr,
                    triggerMode: TooltipTriggerMode.tap,
                    child: const Padding(
                      padding: EdgeInsetsDirectional.only(start: 4),
                      child: Icon(
                        Icons.info_outline_rounded,
                        size: 13,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
              ],
            ),
            if (d.arabic.isNotEmpty)
              Text(
                d.arabic,
                key: const Key('tasbeeh-active-arabic'),
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: AppFonts.arabic,
                  fontSize: 24,
                  height: 1.5,
                  color: AppColors.goldLight,
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  p.custom ? p.name : 'Free count'.tr,
                  key: const Key('tasbeeh-active-name'),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Rd.display(context, size: 20, color: Colors.white),
                ),
              ),
            // Transliteration is Latin script: English UI only.
            if (translit)
              Text(
                d.transliteration,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.goldLight,
                  fontSize: 13,
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                ),
              ),
            if (meaning.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: urdu
                    ? MixedScriptText(
                        meaning,
                        key: const Key('tasbeeh-active-meaning'),
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        maxLines: 2,
                        style: AppFonts.urduReadingStyle(
                          13,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        meaning,
                        key: const Key('tasbeeh-active-meaning'),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.25,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Outlined pill button with a gold hairline.
class _PillButton extends StatelessWidget {
  const _PillButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.compact = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  /// Icon only (the label becomes the tooltip).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final style = OutlinedButton.styleFrom(
      foregroundColor: Rd.ink(context),
      backgroundColor: Rd.card(context),
      side: BorderSide(color: AppColors.accent.withValues(alpha: 0.55)),
      shape: const StadiumBorder(),
      padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 14),
      minimumSize: const Size(40, 38),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );
    if (compact) {
      return Tooltip(
        message: label,
        child: OutlinedButton(
          onPressed: onPressed,
          style: style,
          child: Icon(icon, size: 18),
        ),
      );
    }
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: style,
      icon: Icon(icon, size: 18),
      label: Text(label),
    );
  }
}

/// The overflow menu (custom tasbeeh, vibration, sound, reset) on a round
/// button that matches the header's.
class _MenuButton extends StatelessWidget {
  const _MenuButton({required this.c});
  final TasbeehController c;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Rd.card(context),
      shape: CircleBorder(side: BorderSide(color: Rd.line(context))),
      child: SizedBox(
        width: 42,
        height: 42,
        child: PopupMenuButton<String>(
          padding: EdgeInsets.zero,
          icon: Icon(Icons.more_vert_rounded, size: 21, color: Rd.ink(context)),
          color: Rd.card(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Rd.line(context)),
          ),
          onSelected: (v) {
            switch (v) {
              case 'custom':
                TasbeehPage._showCustomDialog(c);
              case 'haptics':
                c.setHaptics(!c.haptics.value);
              case 'sound':
                c.setSound(!c.sound.value);
              case 'reset':
                c.reset();
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(
              value: 'custom',
              child: Text('Create custom tasbeeh'.tr),
            ),
            PopupMenuItem(
              value: 'haptics',
              child: Text(
                c.haptics.value
                    ? 'Turn vibration off'.tr
                    : 'Turn vibration on'.tr,
              ),
            ),
            PopupMenuItem(
              value: 'sound',
              child: Text(
                c.sound.value ? 'Turn sound off'.tr : 'Turn sound on'.tr,
              ),
            ),
            PopupMenuItem(value: 'reset', child: Text('Reset'.tr)),
          ],
        ),
      ),
    );
  }
}

/// The user's own tasbeehs: pick one, delete one, or create another.
class _CustomList extends StatelessWidget {
  const _CustomList({required this.c});
  final TasbeehController c;

  @override
  Widget build(BuildContext context) {
    final list = c.custom.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RdSectionHeader('My tasbeehs'.tr),
        for (final x in list)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: RdCard(
              key: Key('tasbeeh-custom-${x.id}'),
              radius: 18,
              padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 4, 10),
              borderColor: c.presetId.value == x.id ? AppColors.accent : null,
              onTap: () => c.select(x.id),
              child: Row(
                children: [
                  ArchBadge(_targetLabel(x.steps.first.target), size: 30),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          x.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Rd.title(context, size: 14.5),
                        ),
                        if (x.steps.first.arabic.isNotEmpty)
                          Text(
                            x.steps.first.arabic,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              fontFamily: AppFonts.arabic,
                              fontSize: 16,
                              color: Rd.eyebrowColor(context),
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Delete'.tr,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: Rd.muted(context),
                    ),
                    onPressed: () => TasbeehPage._confirmDelete(c, x),
                  ),
                ],
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: RdCard(
            key: const Key('tasbeeh-create-custom'),
            radius: 18,
            dashed: true,
            borderColor: AppColors.accent.withValues(alpha: 0.6),
            color: Colors.transparent,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
            onTap: () => TasbeehPage._showCustomDialog(c),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_rounded, color: Rd.eyebrowColor(context)),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Create custom tasbeeh'.tr,
                    style: Rd.title(
                      context,
                      size: 14,
                      color: Rd.eyebrowColor(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The big round counter with progress ring and tap animation.
class TasbeehCounter extends StatefulWidget {
  const TasbeehCounter({super.key, this.size = 260, this.dark = false});
  final double size;
  final bool dark;

  @override
  State<TasbeehCounter> createState() => _TasbeehCounterState();
}

class _TasbeehCounterState extends State<TasbeehCounter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 90),
  );

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  void _tap(TasbeehController c) {
    c.increment();
    _press.forward(from: 0).then((_) {
      if (mounted) _press.reverse();
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller();
    final s = widget.size;
    final dark = widget.dark || Rd.isDark(context);
    final ring = s * 0.84;
    final medal = s * 0.66;
    return Obx(() {
      final t = c.target;
      final done = c.completed.value;
      final progress = done
          ? 1.0
          : t > 0
          ? c.count.value / t
          : (c.count.value % 100) / 100;
      return Semantics(
        button: true,
        label: 'Tap to count'.tr,
        value: '${c.count.value}',
        child: GestureDetector(
          key: const ValueKey('tasbeeh-counter'),
          behavior: HitTestBehavior.opaque,
          onTap: () => _tap(c),
          child: AnimatedBuilder(
            animation: _press,
            builder: (_, child) =>
                Transform.scale(scale: 1 - _press.value * 0.04, child: child),
            child: SizedBox(
              width: s,
              height: s * 1.14,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  // The mihrab arch the medallion sits in.
                  Positioned.fill(
                    child: CustomPaint(
                      painter: MihrabOutlinePainter(
                        color: AppColors.accent.withValues(
                          alpha: widget.dark ? 0.45 : 0.6,
                        ),
                        fill: widget.dark
                            ? Colors.white.withValues(alpha: 0.03)
                            : Rd.tint(context).withValues(alpha: 0.7),
                        shoulder: 0.5,
                        stroke: 1.4,
                        inner: 7,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(bottom: s * 0.05),
                    child: SizedBox.square(
                      dimension: ring,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          TweenAnimationBuilder<double>(
                            tween: Tween(end: progress),
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                            builder: (_, v, _) => CustomPaint(
                              size: Size.square(ring),
                              painter: ProgressRingPainter(
                                progress: v,
                                track: dark
                                    ? Colors.white.withValues(alpha: 0.10)
                                    : AppColors.secondary.withValues(
                                        alpha: 0.10,
                                      ),
                                color: AppColors.accent,
                                stroke: s * 0.045,
                                segments: t > 0 && t <= 100 ? t : 0,
                              ),
                            ),
                          ),
                          Container(
                            width: medal,
                            height: medal,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: dark
                                  ? AppColors.headerGradientDark
                                  : AppColors.headerGradient,
                              border: Border.all(
                                color: AppColors.accent.withValues(alpha: 0.8),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.secondary.withValues(
                                    alpha: 0.35,
                                  ),
                                  blurRadius: 24,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Positioned.fill(
                                  child: CustomPaint(
                                    painter: IslamicPatternPainter(
                                      color: AppColors.accent.withValues(
                                        alpha: 0.10,
                                      ),
                                      cell: medal / 4,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      AnimatedSwitcher(
                                        duration: const Duration(
                                          milliseconds: 140,
                                        ),
                                        transitionBuilder: (w, a) =>
                                            ScaleTransition(scale: a, child: w),
                                        child: FittedBox(
                                          key: ValueKey(
                                            '${c.step.value}-${c.count.value}',
                                          ),
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            '${c.count.value}',
                                            maxLines: 1,
                                            style:
                                                Rd.display(
                                                  context,
                                                  size: s * 0.21,
                                                  color: AppColors.goldLight,
                                                  height: 1.1,
                                                ).copyWith(
                                                  fontFeatures: const [
                                                    FontFeature.tabularFigures(),
                                                  ],
                                                ),
                                          ),
                                        ),
                                      ),
                                      Text(
                                        t > 0
                                            ? 'of @n'.trParams({'n': '$t'})
                                            : 'Tap to count'.tr,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: (s * 0.065).clamp(
                                            10.0,
                                            14.0,
                                          ),
                                          color: Colors.white.withValues(
                                            alpha: 0.8,
                                          ),
                                        ),
                                      ),
                                      if (done)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 4,
                                          ),
                                          child: Text(
                                            'Completed ✓'.tr,
                                            maxLines: 1,
                                            style: const TextStyle(
                                              color: AppColors.accent,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}

/// Distraction-free full-screen counter: tap anywhere.
class TasbeehFocusPage extends StatefulWidget {
  const TasbeehFocusPage({super.key});

  @override
  State<TasbeehFocusPage> createState() => _TasbeehFocusPageState();
}

class _TasbeehFocusPageState extends State<TasbeehFocusPage> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller();
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: c.increment,
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: Obx(() {
                  final d = c.dhikr;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (d.arabic.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Text(
                            d.arabic,
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                            style: const TextStyle(
                              fontFamily: AppFonts.arabic,
                              fontSize: 28,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),
                      IgnorePointer(
                        child: TasbeehCounter(
                          size: size.shortestSide * 0.72,
                          dark: true,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Tap anywhere to count'.tr,
                        style: const TextStyle(color: Colors.white38),
                      ),
                    ],
                  );
                }),
              ),
              PositionedDirectional(
                top: 4,
                start: 4,
                child: IconButton(
                  tooltip: 'Close'.tr,
                  color: Colors.white54,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: Get.back,
                ),
              ),
              PositionedDirectional(
                top: 4,
                end: 4,
                child: Obx(
                  () => IconButton(
                    tooltip: 'Undo'.tr,
                    color: Colors.white54,
                    icon: const Icon(Icons.undo_rounded),
                    onPressed: c.canUndo.value ? c.undo : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
