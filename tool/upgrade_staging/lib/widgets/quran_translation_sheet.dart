import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:quran_app/data/quran_translations.dart';
import 'package:quran_app/l10n/app_localizations.dart';
import 'package:quran_app/providers/settings_provider.dart';
import 'package:quran_app/rescoures/appcolor.dart';

/// Bottom sheet: choose the primary Qur'an translation and optional extra
/// translations shown under it. Reading position is not affected.
Future<void> showQuranTranslationSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Appcolor.bg,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => const _QuranTranslationSheet(),
  );
}

class _QuranTranslationSheet extends StatelessWidget {
  const _QuranTranslationSheet();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = context.watch<SettingsProvider>();
    final primary = settings.quranTranslation;
    final extras = settings.extraTranslationIds;

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.8,
      child: Column(children: [
        const SizedBox(height: 10),
        Container(width: 40, height: 4, decoration: BoxDecoration(color: Appcolor.brown200, borderRadius: BorderRadius.circular(2))),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
          child: Row(children: [
            const Icon(Icons.translate, color: Appcolor.goldAccent),
            const SizedBox(width: 8),
            Expanded(child: Text(l.quranTranslation, style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.bold, color: Appcolor.brown800))),
          ]),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              _header(l.translationLanguage),
              for (final t in QuranTranslations.all)
                RadioListTile<String>(
                  value: t.id,
                  groupValue: primary.id,
                  activeColor: Appcolor.goldAccent,
                  dense: true,
                  title: Text(t.languageName, style: GoogleFonts.lato(fontWeight: FontWeight.bold, color: Appcolor.brown800)),
                  subtitle: Text(l.translatorName(t.translator), style: GoogleFonts.lato(fontSize: 12, color: Appcolor.brown400)),
                  onChanged: (v) => settings.setQuranTranslation(v!),
                ),
              const Divider(),
              _header(l.additionalTranslations),
              for (final t in QuranTranslations.all.where((t) => t.id != primary.id))
                CheckboxListTile(
                  value: extras.contains(t.id),
                  activeColor: Appcolor.goldAccent,
                  dense: true,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(t.languageName, style: GoogleFonts.lato(color: Appcolor.brown800)),
                  subtitle: Text(t.translator, style: GoogleFonts.lato(fontSize: 12, color: Appcolor.brown400)),
                  onChanged: (_) => settings.toggleExtraTranslation(t.id),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 12, 8, 24),
                child: Text(l.translationSourceNote, style: GoogleFonts.lato(fontSize: 11, color: Appcolor.brown600, height: 1.5)),
              ),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _header(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
        child: Text(t, style: GoogleFonts.lato(fontSize: 12, fontWeight: FontWeight.w900, color: Appcolor.goldAccent, letterSpacing: 0.8)),
      );
}
