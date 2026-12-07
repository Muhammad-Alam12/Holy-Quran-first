import 'package:quran_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:quran_app/models/taqeebat.dart';
import 'package:quran_app/providers/dua2_provider.dart';
import 'package:quran_app/providers/settings_provider.dart';
import 'package:quran_app/rescoures/appcolor.dart';
import 'package:quran_app/widgets/dua_daywise_chrome.dart';

// ─────────────────────────────────────────────
// Prayer time display metadata
// ─────────────────────────────────────────────
class _PrayerMeta {
  final String key;
  final String nameEn;
  final String nameUr;
  final Color color;
  final IconData icon;
  const _PrayerMeta({required this.key, required this.nameEn, required this.nameUr, required this.color, required this.icon});
}

const _prayerMetas = [
  _PrayerMeta(key: 'Fajr', nameEn: 'Fajr (Dawn)', nameUr: 'فجر', color: Color(0xFF1565C0), icon: Icons.wb_twilight),
  _PrayerMeta(key: 'Dhuhr/Asr', nameEn: 'Dhuhr / Asr', nameUr: 'ظہر / عصر', color: Color(0xFFF57F17), icon: Icons.wb_sunny),
  _PrayerMeta(key: 'Asr', nameEn: 'Asr (Afternoon)', nameUr: 'عصر', color: Color(0xFFFF6F00), icon: Icons.filter_drama),
  _PrayerMeta(key: 'Maghrib', nameEn: 'Maghrib (Sunset)', nameUr: 'مغرب', color: Color(0xFF6A1B9A), icon: Icons.nights_stay),
  _PrayerMeta(key: 'Isha', nameEn: "Isha' (Night)", nameUr: 'عشاء', color: Color(0xFF0D47A1), icon: Icons.dark_mode),
];

_PrayerMeta _metaFor(String prayerName) {
  return _prayerMetas.firstWhere((m) => m.key == prayerName,
      orElse: () => _PrayerMeta(key: prayerName, nameEn: prayerName, nameUr: prayerName, color: Appcolor.brown800, icon: Icons.auto_awesome));
}

// ─────────────────────────────────────────────
// Taqeebat Namaz Grid Screen
// ─────────────────────────────────────────────
class TaqeebatNamazScreen extends StatelessWidget {
  const TaqeebatNamazScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<Dua2Provider, SettingsProvider>(
      builder: (context, duaProvider, settings, _) {
        final isUrdu = settings.language == 'ur';
        final hubTitle = isUrdu ? 'تعقیبات نماز' : AppLocalizations.of(context).taqeebatNamaz;

        Widget hubSliver() => buildDuaDaywiseHubSliverAppBar(
              context: context,
              isUrdu: isUrdu,
              settings: settings,
              titleText: hubTitle,
              subtitleText: isUrdu ? 'نماز کے بعد کی دعائیں' : AppLocalizations.of(context).postPrayerSupplicationsTitle,
              descriptionText:
                  isUrdu ? 'ہر نماز کے بعد پڑھی جانے والی تعقیبات' : AppLocalizations.of(context).adhkarAfterPrayer,
              heroIcon: Icons.self_improvement,
            );

        return Scaffold(
          backgroundColor: Appcolor.bg,
          body: duaProvider.isLoading
              ? CustomScrollView(
                  slivers: [
                    hubSliver(),
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: CircularProgressIndicator(color: Appcolor.goldAccent)),
                    ),
                  ],
                )
              : duaProvider.taqeebatList.isEmpty
                  ? CustomScrollView(
                      slivers: [
                        hubSliver(),
                        SliverFillRemaining(hasScrollBody: false, child: _buildEmpty(isUrdu)),
                      ],
                    )
                  : CustomScrollView(
                      slivers: [
                        hubSliver(),
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) => _buildPrayerCard(context, duaProvider.taqeebatList[index], isUrdu, index),
                              childCount: duaProvider.taqeebatList.length,
                            ),
                          ),
                        ),
                      ],
                    ),
        );
      },
    );
  }

  Widget _buildPrayerCard(BuildContext context, TaqeebatCollection collection, bool isUrdu, int index) {
    final meta = _metaFor(collection.prayerName);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFF8F3E7), Color(0xFFF1E4C8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.brown.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ListTile(
          minTileHeight: 60,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xFF8D6E63), Color(0xFF5D4037)],
              ),
            ),
            child: CircleAvatar(
              radius: 22,
              backgroundColor: Colors.transparent,
              child: Text(
                '${index + 1}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
          ),
          title: Text(
            isUrdu ? meta.nameUr : meta.nameEn,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: GoogleFonts.amiri(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Colors.brown[900],
              height: 1.4,
            ),
          ),
          trailing: Icon(
            Icons.arrow_forward_ios_rounded,
            size: 16,
            color: Colors.brown[600],
          ),
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => TaqeebatDetailScreen(collection: collection)));
          },
        ),
      ),
    );
  }

  Widget _buildEmpty(bool isUrdu) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.self_improvement, size: 64, color: Appcolor.brown200),
      const SizedBox(height: 16),
      Text(isUrdu ? 'تعقیبات لوڈ نہیں ہوئیں' : 'No Taqeebat loaded', style: GoogleFonts.lato(color: Appcolor.brown400, fontSize: 16)),
    ]));
  }
}

// ─────────────────────────────────────────────
// Taqeebat Detail Screen — both translations
// ─────────────────────────────────────────────
class TaqeebatDetailScreen extends StatelessWidget {
  final TaqeebatCollection collection;
  const TaqeebatDetailScreen({super.key, required this.collection});

  @override
  Widget build(BuildContext context) {
    final meta = _metaFor(collection.prayerName);
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        final isUrdu = settings.language == 'ur';
        final barTitle = isUrdu ? meta.nameUr : meta.nameEn;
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
                  ? GoogleFonts.notoNastaliqUrdu(color: Appcolor.brown800, fontWeight: FontWeight.bold, fontSize: 17, height: 2.0)
                  : GoogleFonts.playfairDisplay(color: Appcolor.brown800, fontWeight: FontWeight.bold, fontSize: 20),
            ),
            actions: [
              _taqeebatDetailLangChip(isUrdu, settings),
              const SizedBox(width: 4),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isUrdu ? '${collection.sections.length} دعائیں' : '${collection.sections.length} supplications',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.lato(color: Appcolor.brown600, fontSize: 12),
                ),
                const SizedBox(height: 12),
                for (final section in collection.sections) _buildSectionCard(section, isUrdu, meta),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _taqeebatDetailLangChip(bool isUrdu, SettingsProvider settings) {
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

  Widget _buildSectionCard(TaqeebatSection section, bool isUrdu, _PrayerMeta meta) {
    final arabicLines = section.effectiveArabicLines;
    final urduLines = section.effectiveUrduLines;
    final englishLines = section.effectiveEnglishLines;

    return Container(
      margin: const EdgeInsets.only(top: 16),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(20),
        border: Border.all(color: meta.color.withOpacity(0.1)),
        boxShadow: [BoxShadow(color: meta.color.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // Section header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(color: meta.color.withOpacity(0.08), borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
          child: Row(children: [
            Container(width: 32, height: 32, decoration: BoxDecoration(color: meta.color, borderRadius: BorderRadius.circular(8)),
              child: Center(child: Text(section.sectionNumber, style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)))),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isUrdu
                    ? (section.sectionTitleUrdu?.trim().isNotEmpty == true
                        ? section.sectionTitleUrdu!
                        : 'حصہ نمبر ${section.sectionNumber}')
                    : section.sectionTitle,
                textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: meta.color,
                        height: 2.0,
                      )
                    : GoogleFonts.lato(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: meta.color,
                        height: 1.4,
                      ),
              ),
            ),
          ]),
        ),
        // Arabic text
        if (arabicLines.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(children: arabicLines.map((line) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(line, textAlign: TextAlign.center, textDirection: TextDirection.rtl,
                style: const TextStyle(fontFamily: 'AmiriQuran', fontSize: 20, height: 2.2, color: Appcolor.brown800, fontWeight: FontWeight.bold)),
            )).toList()),
          ),
        // BOTH translations
        if (urduLines.isNotEmpty || englishLines.isNotEmpty)
          _buildBothTranslationBlock(urduLines, englishLines, isUrdu),
        // Importance
        if (_hasText(section.importanceUrdu) || _hasText(section.importanceEnglish))
          _buildDualMeta(icon: Icons.star_outline, color: const Color(0xFFF9A825), labelUr: 'اہمیت', labelEn: 'Importance', textUr: section.importanceUrdu, textEn: section.importanceEnglish, isUrdu: isUrdu),
        // Source
        // if (isUrdu)
        //   if (_hasText(section.sourceUrdu))
        //     _buildMetaUrdu(icon: Icons.verified_outlined, color: Appcolor.green700, label: 'ماخذ', text: section.sourceUrdu!)
        // else
        //   if (_hasText(section.sourceEnglish) || _hasText(section.source))
        //     _buildMeta(
        //       icon: Icons.verified_outlined,
        //       color: Appcolor.green700,
        //       label: 'Source',
        //       text: section.sourceEnglish ?? section.source!,
        //     ),
        const SizedBox(height: 4),
      ]),
    );
  }

  bool _hasText(String? s) => s != null && s.isNotEmpty;

  Widget _buildBothTranslationBlock(List<String> urduLines, List<String> englishLines, bool isUrdu) {
    if (isUrdu && urduLines.isEmpty) return const SizedBox.shrink();
    if (!isUrdu && englishLines.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Appcolor.green700.withOpacity(0.04),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Appcolor.green700.withOpacity(0.12)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (isUrdu) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: Appcolor.green700.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Text('اردو ترجمہ', style: GoogleFonts.notoNastaliqUrdu(fontSize: 10, color: Appcolor.green700, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 6),
            ...urduLines.map((line) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(line, textAlign: TextAlign.right, textDirection: TextDirection.rtl,
                style: GoogleFonts.notoNastaliqUrdu(fontSize: 14, color: Appcolor.green700, height: 2.1)),
            )),
          ] else ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: Appcolor.brown800.withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
              child: Text('English Translation', style: GoogleFonts.lato(fontSize: 10, color: Appcolor.brown600, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 6),
            ...englishLines.map((line) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(line, textAlign: TextAlign.left, textDirection: TextDirection.ltr,
                style: GoogleFonts.lato(fontSize: 13, color: Appcolor.brown600, height: 1.7)),
            )),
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
      child: Container(
        padding: const EdgeInsets.all(12),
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

  Widget _buildMeta({required IconData icon, required Color color, required String label, required String text}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: color.withOpacity(0.05), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withOpacity(0.12))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Icon(icon, color: color, size: 14), const SizedBox(width: 6), Text(label, style: GoogleFonts.lato(fontSize: 11, fontWeight: FontWeight.bold, color: color))]),
          const SizedBox(height: 6),
          Text(text, style: GoogleFonts.lato(fontSize: 12, color: Appcolor.brown600, height: 1.6)),
        ]),
      ),
    );
  }

  Widget _buildMetaUrdu({
    required IconData icon,
    required Color color,
    required String label,
    required String text,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.12)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              textDirection: TextDirection.rtl,
              children: [
                Icon(icon, color: color, size: 14),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: GoogleFonts.notoNastaliqUrdu(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: color,
                    height: 1.8,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              text,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: GoogleFonts.notoNastaliqUrdu(
                fontSize: 12,
                color: Appcolor.brown600,
                height: 2.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
