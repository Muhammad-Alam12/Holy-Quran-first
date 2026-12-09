import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/quran_languages.dart';
import '../../../../core/services/settings_service.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../../../core/widgets/ui_kit.dart';

/// Bottom sheet: font sizes, translation language/visibility, theme.
class ReaderSettingsSheet extends StatelessWidget {
  const ReaderSettingsSheet({super.key});

  static Future<void> show() =>
      Get.bottomSheet(const ReaderSettingsSheet(), isScrollControlled: true);

  @override
  Widget build(BuildContext context) {
    final s = Get.find<SettingsService>();
    final theme = Theme.of(context);
    return SheetSurface(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: SingleChildScrollView(
        child: Obx(
        () => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SheetHandle(),
            Text('Reading settings'.tr, style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            Text(
              'بِسْمِ اللّٰهِ',
              textDirection: TextDirection.rtl,
              style: AppFonts.quranStyle(size: s.arabicFontSize.value),
            ),
            _SliderRow(
              label: 'Arabic size'.tr,
              value: s.arabicFontSize.value,
              min: SettingsService.minArabicSize,
              max: SettingsService.maxArabicSize,
              onChanged: s.setArabicFontSize,
            ),
            _SliderRow(
              label: 'English text size'.tr,
              value: s.translationFontSize.value,
              min: SettingsService.minTranslationSize,
              max: SettingsService.maxTranslationSize,
              onChanged: s.setTranslationFontSize,
            ),
            _SliderRow(
              label: 'Urdu text size'.tr,
              value: s.urduFontSize.value,
              min: SettingsService.minUrduSize,
              max: SettingsService.maxUrduSize,
              onChanged: s.setUrduFontSize,
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text('Show translation'.tr),
              value: s.showTranslation.value,
              onChanged: s.setShowTranslation,
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text('Show transliteration'.tr),
              value: s.showTransliteration.value,
              onChanged: s.setShowTransliteration,
            ),
            const SizedBox(height: 4),
            Text('Translation'.tr, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            // v1.2.0: FIRST's 15 Tanzil translations (verbatim, with
            // translator attribution).
            for (final lang in QuranLanguages.all)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  QuranLanguages.byCode(s.translationLang.value).code ==
                          lang.code
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: theme.colorScheme.primary,
                ),
                title: Text(lang.label),
                subtitle: Text(lang.translator),
                onTap: () => s.setTranslationLang(lang.code),
              ),
            Text(
              'Translations: Tanzil.net (tanzil.net/trans), used as published.'
                  .tr,
              style: theme.textTheme.bodySmall,
            ),
            SizedBox(height: 16),
            Text('Theme'.tr, style: theme.textTheme.labelLarge),
            SizedBox(height: 8),
            SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode_rounded),
                  label: Text('Light'.tr),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode_rounded),
                  label: Text('Dark'.tr),
                ),
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.phone_android_rounded),
                  label: Text('System'.tr),
                ),
              ],
              selected: {s.themeMode.value},
              onSelectionChanged: (v) => s.setThemeMode(v.first),
            ),
          ],
        ),
      ),
    ),
    ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 120, child: Text(label)),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: (max - min).round(),
            label: value.round().toString(),
            onChanged: onChanged,
          ),
        ),
        SizedBox(width: 28, child: Text('${value.round()}')),
      ],
    );
  }
}
