import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../../../core/utils/arabic_utils.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/services/tts_service.dart';
import '../../../../core/widgets/speak_sheet.dart';
import '../../domain/entities/ayah.dart';
import '../../../../core/utils/script_text.dart';

/// v1.5.0 (mushaf page): one ayah as a line of the manuscript page: the
/// Arabic with a round gold end-of-ayah medallion, then (when shown) the
/// transliteration and the numbered translation. Tapping the ayah selects
/// it and shows its actions (listen, ask AI, bookmark, copy, share); a
/// long press opens Listen directly.
class AyahCard extends StatelessWidget {
  const AyahCard({
    super.key,
    required this.ayah,
    required this.arabicFontSize,
    required this.translationFontSize,
    required this.showTranslation,
    required this.showTransliteration,
    required this.translationIsRtl,
    this.translationLangCode = 'en',
    required this.isBookmarked,
    required this.isHighlighted,
    required this.onBookmark,
    required this.onCopy,
    required this.onShare,
    this.isSelected = false,
    this.onTap,
  });

  final Ayah ayah;
  final double arabicFontSize;
  final double translationFontSize;
  final bool showTranslation;
  final bool showTransliteration;
  final bool translationIsRtl;

  /// ISO code of the shown translation (picks its font).
  final String translationLangCode;
  final bool isBookmarked;
  final bool isHighlighted;
  final VoidCallback onBookmark;
  final VoidCallback onCopy;
  final VoidCallback onShare;

  /// Selected (tapped): the ayah is tinted and shows its action row.
  final bool isSelected;
  final VoidCallback? onTap;

  /// Listen to the ayah, slowly or word by word, or to its translation.
  static void speak(Ayah ayah, String translationLangCode) => showSpeakSheet(
    title: '${'Ayah'.tr} ${ayah.key}',
    arabicForWords: ayah.arabic,
    copyText: [ayah.arabic, ayah.translation].whereType<String>().join('\n\n'),
    items: [
      SpeakItem(
        'Listen to the Arabic'.tr,
        ayah.arabic,
        icon: Icons.volume_up_rounded,
        language: 'ar-SA',
      ),
      if (ayah.translation?.isNotEmpty ?? false)
        SpeakItem(
          'Listen to the translation'.tr,
          ayah.translation!,
          icon: Icons.translate_rounded,
          // v1.4.0: the translation's own voice (pure voice per language).
          language: TtsService.localeFor(translationLangCode),
        ),
      if (ayah.transliteration?.isNotEmpty ?? false)
        SpeakItem(
          'Listen to the transliteration'.tr,
          ayah.transliteration!,
          icon: Icons.abc_rounded,
          language: 'en-US',
        ),
    ],
  );

  static void askAi(Ayah ayah) => Get.toNamed(
    AppRoutes.aiChat,
    arguments: {
      'prompt':
          'Explain Quran @ref in simple words: its meaning, context and lessons.'
              .trParams({'ref': ayah.key}),
    },
  );

  void _openSpeak() => speak(ayah, translationLangCode);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final wide = MediaQuery.sizeOf(context).width >= 600;
    final tinted = isSelected || isHighlighted;
    final translit =
        showTransliteration && (ayah.transliteration?.isNotEmpty ?? false);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onLongPress: _openSpeak,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: EdgeInsets.symmetric(horizontal: wide ? 14 : 6, vertical: 2),
        padding: EdgeInsets.fromLTRB(wide ? 18 : 10, 6, wide ? 18 : 10, 10),
        decoration: BoxDecoration(
          color: tinted
              ? AppColors.accent.withValues(alpha: isSelected ? 0.14 : 0.10)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border(
            bottom: BorderSide(
              color: tinted
                  ? AppColors.accent.withValues(alpha: 0.55)
                  : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Quranic text exactly as provided; the medallion is UI only.
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: ayah.arabic),
                  const TextSpan(text: ' '),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: AyahMedallion(
                      number: ayah.number,
                      size: (arabicFontSize * 1.15).clamp(26.0, 46.0),
                      bookmarked: isBookmarked,
                    ),
                  ),
                ],
              ),
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.justify,
              style: AppFonts.quranStyle(
                size: arabicFontSize,
                color: onSurface,
              ),
            ),
            if (translit) ...[
              const SizedBox(height: 6),
              Text(
                ayah.transliteration!,
                style: TextStyle(
                  fontSize: translationFontSize - 1,
                  fontStyle: FontStyle.italic,
                  height: 1.5,
                  color: AppColors.goldDeep,
                ),
              ),
            ],
            if (showTranslation) ...[
              const SizedBox(height: 6),
              if (ayah.translation?.isNotEmpty ?? false)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  textDirection: translationIsRtl
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        '${ayah.number}',
                        style: TextStyle(
                          fontSize: translationFontSize - 3,
                          fontWeight: FontWeight.w800,
                          color: AppColors.goldDeep,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: MixedScriptText(
                        ayah.translation!,
                        base: translationLangCode == 'ur'
                            ? ScriptKind.urdu
                            : ScriptKind.other,
                        textDirection: translationIsRtl
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        textAlign: TextAlign.start,
                        style: AppFonts.translationStyle(
                          translationLangCode,
                          size: translationFontSize,
                          color: onSurface.withValues(alpha: 0.85),
                        ),
                      ),
                    ),
                  ],
                )
              else
                Text(
                  'Translation not available for this ayah in the selected language.'
                      .tr,
                  style: TextStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: onSurface.withValues(alpha: 0.5),
                  ),
                ),
            ],
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              child: !isSelected
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Wrap(
                        key: Key('ayah-actions-${ayah.key}'),
                        alignment: WrapAlignment.center,
                        children: [
                          _Action(
                            icon: Icons.volume_up_rounded,
                            tooltip: 'Listen'.tr,
                            onTap: _openSpeak,
                          ),
                          _Action(
                            icon: Icons.auto_awesome_rounded,
                            tooltip: 'Ask AI about this ayah'.tr,
                            onTap: () => askAi(ayah),
                          ),
                          _Action(
                            icon: isBookmarked
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            color: isBookmarked ? AppColors.accent : null,
                            tooltip: 'Bookmark'.tr,
                            onTap: onBookmark,
                          ),
                          _Action(
                            icon: Icons.copy_rounded,
                            tooltip: 'Copy'.tr,
                            onTap: onCopy,
                          ),
                          _Action(
                            icon: Icons.share_rounded,
                            tooltip: 'Share'.tr,
                            onTap: onShare,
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

/// Round gold end-of-ayah medallion with the number in Arabic digits.
class AyahMedallion extends StatelessWidget {
  const AyahMedallion({
    super.key,
    required this.number,
    this.size = 32,
    this.bookmarked = false,
  });
  final int number;
  final double size;
  final bool bookmarked;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: bookmarked
            ? AppColors.accent.withValues(alpha: 0.25)
            : Colors.transparent,
        border: Border.all(color: AppColors.accent, width: 2),
      ),
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.accent.withValues(alpha: 0.5),
            width: 0.8,
          ),
        ),
        alignment: Alignment.center,
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: Text(
              ArabicUtils.toArabicDigits(number),
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: AppFonts.arabic,
                fontSize: size * 0.45,
                height: 1.1,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      iconSize: 20,
      color:
          color ??
          Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
      onPressed: onTap,
      icon: Icon(icon),
    );
  }
}
