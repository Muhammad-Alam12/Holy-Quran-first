import 'package:quran_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:quran_app/providers/dua2_provider.dart';
import 'package:quran_app/providers/settings_provider.dart';
import 'package:quran_app/rescoures/appcolor.dart';

// ─────────────────────────────────────────────
// Detail Screen for dua2 collection (Kumayl, Tawassul, etc.)
// Shows all sections with both translations
// ─────────────────────────────────────────────
class OtherDua2DetailScreen extends StatelessWidget {
  final OtherDua2Collection collection;
  const OtherDua2DetailScreen({super.key, required this.collection});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        final isUrdu = settings.language == 'ur';
        final barTitle = isUrdu
            ? (collection.titleUrdu.trim().isNotEmpty ? collection.titleUrdu : collection.title)
            : collection.title;

        return Scaffold(
          backgroundColor: Appcolor.bg,
          appBar: AppBar(
            backgroundColor: Appcolor.bg,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            iconTheme: const IconThemeData(color: Appcolor.brown800),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Appcolor.brown800),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              barTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
              style: isUrdu
                  ? GoogleFonts.notoNastaliqUrdu(color: Appcolor.brown800, fontWeight: FontWeight.bold, fontSize: 18, height: 2.0)
                  : GoogleFonts.playfairDisplay(color: Appcolor.brown800, fontWeight: FontWeight.bold, fontSize: 22),
            ),
            actions: [
              _otherDua2DetailLangChip(isUrdu, settings),
              const SizedBox(width: 4),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int index = 0; index < collection.sections.length; index++)
                  _buildSectionCard(collection.sections[index], index, isUrdu),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _otherDua2DetailLangChip(bool isUrdu, SettingsProvider settings) {
    return GestureDetector(
      onTap: () => settings.setLanguage(isUrdu ? 'en' : 'ur'),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Appcolor.brown800.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Appcolor.brown800.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.translate, color: Appcolor.brown800, size: 16),
            const SizedBox(width: 4),
            Text(isUrdu ? 'EN' : 'اردو', style: GoogleFonts.lato(color: Appcolor.brown800, fontWeight: FontWeight.bold, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(OtherDua2Section section, int index, bool isUrdu) {
    final arabicLines = section.effectiveArabicLines;
    final urduLines = section.effectiveUrduLines;
    final englishLines = section.effectiveEnglishLines;

    return Container(
      margin: const EdgeInsets.only(top: 14),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Appcolor.goldAccent.withOpacity(0.1)),
        boxShadow: [BoxShadow(color: Appcolor.brown800.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(color: Appcolor.goldAccent.withOpacity(0.08), borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
          child: Row(children: [
            Container(width: 30, height: 30, decoration: BoxDecoration(color: Appcolor.goldAccent, borderRadius: BorderRadius.circular(8)),
              child: Center(child: Text(section.sectionNumber, style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)))),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isUrdu ? (section.sectionTitleUr?.trim().isNotEmpty == true ? section.sectionTitleUr! : section.sectionTitle) : section.sectionTitle,
                textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(fontSize: 12, fontWeight: FontWeight.bold, color: Appcolor.brown800, height: 2.0)
                    : GoogleFonts.lato(fontSize: 12, fontWeight: FontWeight.bold, color: Appcolor.brown800, height: 1.4),
              ),
            ),
          ]),
        ),
        // Arabic
        if (arabicLines.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Column(children: arabicLines.map((line) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(line, textAlign: TextAlign.center, textDirection: TextDirection.rtl,
                style: const TextStyle(fontFamily: 'AmiriQuran', fontSize: 20, height: 2.2, color: Appcolor.brown800, fontWeight: FontWeight.bold)),
            )).toList()),
          ),
        // Both translations
        if (urduLines.isNotEmpty || englishLines.isNotEmpty)
          _buildBothTranslations(urduLines, englishLines, isUrdu),
        // Background
        if (_hasText(section.backgroundUrdu) || _hasText(section.backgroundEnglish))
          _buildDualMeta(icon: Icons.history_edu, color: const Color(0xFF4E342E), labelUr: 'پس منظر', labelEn: 'Background', textUr: section.backgroundUrdu, textEn: section.backgroundEnglish, isUrdu: isUrdu),
        // Importance
        if (_hasText(section.importanceUrdu) || _hasText(section.importanceEnglish))
          _buildDualMeta(icon: Icons.star_outline, color: const Color(0xFFF9A825), labelUr: 'اہمیت', labelEn: 'Importance', textUr: section.importanceUrdu, textEn: section.importanceEnglish, isUrdu: isUrdu),
        // Source
        if (_hasText(section.sourceUrdu) || _hasText(section.sourceEnglish) || _hasText(section.source))
          //if (_hasText(section.sourceUrdu) || _hasText(section.sourceEnglish))
          //   _buildDualMeta(icon: Icons.verified_outlined, color: Appcolor.green700, labelUr: 'ماخذ', labelEn: 'Source', textUr: section.sourceUrdu, textEn: section.sourceEnglish, isUrdu: isUrdu)
          // else if (_hasText(section.source))
          //   _buildSingleMeta(icon: Icons.verified_outlined, color: Appcolor.green700, label: isUrdu ? 'ماخذ' : 'Source', text: section.source!),
        // Instructions
        if (_hasText(section.instructions))
          _buildSingleMeta(icon: Icons.info_outline, color: Appcolor.goldAccent, label: 'Instructions', text: section.instructions!),
        const SizedBox(height: 6),
      ]),
    );
  }

  bool _hasText(String? s) => s != null && s.isNotEmpty;

  Widget _buildBothTranslations(List<String> urduLines, List<String> englishLines, bool isUrdu) {
    if (isUrdu && urduLines.isEmpty) return const SizedBox.shrink();
    if (!isUrdu && englishLines.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Appcolor.green700.withOpacity(0.04), borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Appcolor.green700.withOpacity(0.12)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (isUrdu) ...[
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: Appcolor.green700.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Text('اردو ترجمہ', style: GoogleFonts.notoNastaliqUrdu(fontSize: 10, color: Appcolor.green700, fontWeight: FontWeight.bold))),
            const SizedBox(height: 6),
            ...urduLines.map((l) => Padding(padding: const EdgeInsets.only(bottom: 4),
              child: Text(l, textAlign: TextAlign.right, textDirection: TextDirection.rtl,
                style: GoogleFonts.notoNastaliqUrdu(fontSize: 14, color: Appcolor.green700, height: 2.1)))),
          ] else ...[
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: Appcolor.brown800.withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
              child: Text('English Translation', style: GoogleFonts.lato(fontSize: 10, color: Appcolor.brown600, fontWeight: FontWeight.bold))),
            const SizedBox(height: 6),
            ...englishLines.map((l) => Padding(padding: const EdgeInsets.only(bottom: 4),
              child: Text(l, textAlign: TextAlign.left, textDirection: TextDirection.ltr,
                style: GoogleFonts.lato(fontSize: 13, color: Appcolor.brown600, height: 1.7)))),
          ],
        ]),
      ),
    );
  }

  Widget _buildDualMeta({required IconData icon, required Color color, required String labelUr, required String labelEn, String? textUr, String? textEn, required bool isUrdu}) {
    if (isUrdu && !_hasText(textUr)) return const SizedBox.shrink();
    if (!isUrdu && !_hasText(textEn)) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Container(padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: color.withOpacity(0.05), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withOpacity(0.12))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(
            textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
            children: [Icon(icon, color: color, size: 14), const SizedBox(width: 6), Text(isUrdu ? labelUr : labelEn, style: GoogleFonts.lato(fontSize: 11, fontWeight: FontWeight.bold, color: color))]
          ),
          const SizedBox(height: 6),
          if (isUrdu)
            Text(textUr!, textAlign: TextAlign.right, textDirection: TextDirection.rtl, style: GoogleFonts.notoNastaliqUrdu(fontSize: 12, color: Appcolor.brown600, height: 2.0))
          else
            Text(textEn!, textAlign: TextAlign.left, textDirection: TextDirection.ltr, style: GoogleFonts.lato(fontSize: 12, color: Appcolor.brown600, height: 1.6)),
        ]),
      ),
    );
  }

  Widget _buildSingleMeta({required IconData icon, required Color color, required String label, required String text}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Container(padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: color.withOpacity(0.05), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withOpacity(0.12))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Icon(icon, color: color, size: 14), const SizedBox(width: 6), Text(label, style: GoogleFonts.lato(fontSize: 11, fontWeight: FontWeight.bold, color: color))]),
          const SizedBox(height: 6),
          Text(text, style: GoogleFonts.lato(fontSize: 12, color: Appcolor.brown600, height: 1.6)),
        ]),
      ),
    );
  }
}
