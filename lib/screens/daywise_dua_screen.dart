import 'package:quran_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:quran_app/models/daywise_dua.dart';
import 'package:quran_app/providers/dua2_provider.dart';
import 'package:quran_app/providers/settings_provider.dart';
import 'package:quran_app/rescoures/appcolor.dart';

class DaywiseDuaScreen extends StatelessWidget {
  const DaywiseDuaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<Dua2Provider, SettingsProvider>(
      builder: (context, duaProvider, settings, _) {
        final collection = duaProvider.daywiseDuas;
        final isUrdu = settings.language == 'ur';

        if (collection == null) {
          return const Scaffold(
            backgroundColor: Appcolor.bg,
            body: Center(child: CircularProgressIndicator(color: Appcolor.goldAccent)),
          );
        }

        return Scaffold(
          backgroundColor: Appcolor.bg,
          body: CustomScrollView(
            slivers: [
              _buildSliverAppBar(context, collection, isUrdu, settings),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildDayTile(context, collection.sections[index], index, isUrdu),
                    childCount: collection.sections.length,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  SliverAppBar _buildSliverAppBar(BuildContext context, DaywiseDuaCollection collection, bool isUrdu, SettingsProvider settings) {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      stretch: true,
      backgroundColor: Appcolor.brown800,
      leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20), onPressed: () => Navigator.pop(context)),
      actions: [
        GestureDetector(
          onTap: () => settings.setLanguage(isUrdu ? 'en' : 'ur'),
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white30)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.translate, color: Colors.white, size: 16),
              const SizedBox(width: 4),
              Text(isUrdu ? 'EN' : 'اردو', style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
            ]),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        titlePadding: EdgeInsets.zero,
        title: LayoutBuilder(builder: (ctx, constraints) {
          final isCollapsed = constraints.maxHeight <= kToolbarHeight + MediaQuery.of(ctx).padding.top;
          if (!isCollapsed) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              isUrdu
                  ? (collection.titleUrdu.trim().isNotEmpty ? collection.titleUrdu : collection.title)
                  : collection.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
            ),
          );
        }),
        background: Stack(fit: StackFit.expand, children: [
          Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Appcolor.brown800, Color(0xFF1B0000)], begin: Alignment.topRight, end: Alignment.bottomLeft))),
          Center(child: Opacity(opacity: 0.06, child: Icon(Icons.calendar_today, size: 160, color: Appcolor.goldAccent))),
          Positioned(bottom: 40, left: 20, right: 20, child: Column(children: [
            const Icon(Icons.calendar_today, color: Appcolor.goldAccent, size: 28),
            const SizedBox(height: 8),
            Text(
              isUrdu
                  ? (collection.titleUrdu.trim().isNotEmpty ? collection.titleUrdu : 'ہفتے کے دنوں کی دعائیں')
                  : collection.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
              style: isUrdu
                  ? GoogleFonts.notoNastaliqUrdu(fontSize: 15, color: Colors.white, fontWeight: FontWeight.bold, height: 2.0)
                  : GoogleFonts.playfairDisplay(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text('${collection.sections.length} days', style: GoogleFonts.lato(color: Colors.white54, fontSize: 11)),
            if (collection.description.isNotEmpty)
              Padding(padding: const EdgeInsets.only(top: 4),
                child: Text(isUrdu ? collection.description : collection.descriptionEnglish, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
                  style: GoogleFonts.lato(color: Colors.white38, fontSize: 10))),
          ])),
          Positioned(bottom: -1, left: 0, right: 0, height: 36, child: Container(decoration: const BoxDecoration(color: Appcolor.bg, borderRadius: BorderRadius.vertical(top: Radius.circular(36))))),
        ]),
      ),
    );
  }

  Widget _buildDayTile(BuildContext context, DaywiseDuaItem section, int index, bool isUrdu) {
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
            isUrdu ? section.dayUrdu : section.dayEnglish,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: GoogleFonts.amiri(
              fontSize: 24,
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
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DaywiseDuaDetailScreen(
                  section: section,
                  index: index,
                  title: isUrdu ? section.dayUrdu : section.dayEnglish,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class DaywiseDuaDetailScreen extends StatelessWidget {
  final DaywiseDuaItem section;
  final int index;
  final String title;

  const DaywiseDuaDetailScreen({super.key, required this.section, required this.index, required this.title});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        final isUrdu = settings.language == 'ur';
        final arabicLines = section.arabicTextLines;
        final urduLines = section.urduTranslationLines;
        final englishLines = section.englishTranslationLines;

        return Scaffold(
          backgroundColor: Appcolor.bg,
          appBar: AppBar(
            backgroundColor: Appcolor.bg,
            elevation: 0,
            leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new, color: Appcolor.brown800), onPressed: () => Navigator.pop(context)),
            title: Text(title, style: GoogleFonts.playfairDisplay(color: Appcolor.brown800, fontWeight: FontWeight.bold, fontSize: 24)),
            actions: [
              _buildLangToggle(isUrdu, settings),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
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
                          child: Center(child: Text('${index + 1}', style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)))),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(isUrdu ? section.dayUrdu : section.dayEnglish, 
                            textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
                            style: GoogleFonts.lato(fontSize: 14, fontWeight: FontWeight.bold, color: Appcolor.brown800, height: 1.4)),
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
                    
                    // Importance
                    if (_hasText(section.importanceUrdu) || _hasText(section.importanceEnglish))
                      _buildDualMeta(icon: Icons.star_outline, color: const Color(0xFFF9A825), labelUr: 'اہمیت', labelEn: 'Importance', textUr: section.importanceUrdu, textEn: section.importanceEnglish, isUrdu: isUrdu),
                    const SizedBox(height: 6),
                  ]),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLangToggle(bool isUrdu, SettingsProvider settings) {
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
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.translate, color: Appcolor.brown800, size: 16),
          const SizedBox(width: 4),
          Text(isUrdu ? 'EN' : 'اردو', style: GoogleFonts.lato(color: Appcolor.brown800, fontWeight: FontWeight.bold, fontSize: 12)),
        ]),
      ),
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
}
