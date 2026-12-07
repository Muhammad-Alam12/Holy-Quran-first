import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:quran_app/l10n/app_localizations.dart';
import 'package:quran_app/providers/settings_provider.dart';
import 'package:quran_app/rescoures/appcolor.dart';
import 'package:quran_app/services/dua_library_service.dart';
import 'package:quran_app/widgets/dua_daywise_chrome.dart';

/// Mafatih library (418 texts transferred from the reference app).
/// Built from FIRST's existing hub header and list-card styles.
String libraryCategoryLabel(AppLocalizations l, String key) {
  switch (key) {
    case 'sahifa': return l.catSahifa;
    case 'ziyarat': return l.catZiyarat;
    case 'ramadhan': return l.catRamadhan;
    case 'salaat': return l.catSalaat;
    case 'famous': return l.catFamous;
    case 'dhulhijjah': return l.catDhulhijjah;
    case 'daily': return l.catDaily;
    case 'rajab': return l.catRajab;
    case 'shaban': return l.catShaban;
    case 'muharram_eid': return l.catMuharramEid;
    case 'week': return l.catWeek;
  }
  return key;
}

Widget _listCard({required BuildContext context, required bool rtl, required String leading, required String title, String? subtitle, required VoidCallback onTap}) {
  return Directionality(
    textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF8F3E7), Color(0xFFF1E4C8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.brown.withOpacity(0.15), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: ListTile(
        minTileHeight: 60,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [Color(0xFF8D6E63), Color(0xFF5D4037)]),
          ),
          child: CircleAvatar(
            radius: 22,
            backgroundColor: Colors.transparent,
            child: Text(leading, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
          ),
        ),
        title: Text(
          title,
          style: rtl
              ? GoogleFonts.notoNastaliqUrdu(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.brown[900], height: 2.0)
              : GoogleFonts.playfairDisplay(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.brown[900]),
        ),
        subtitle: subtitle == null ? null : Text(subtitle, style: GoogleFonts.lato(fontSize: 12, color: Colors.brown[600])),
        trailing: Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.brown[600]),
        onTap: onTap,
      ),
    ),
  );
}

class DuaLibraryScreen extends StatelessWidget {
  const DuaLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Consumer<SettingsProvider>(builder: (context, settings, _) {
      final isUrdu = settings.language == 'ur';
      return Scaffold(
        backgroundColor: Appcolor.bg,
        body: FutureBuilder<List<LibraryItem>>(
          future: DuaLibraryService.instance.items(),
          builder: (context, snap) {
            final items = snap.data ?? const <LibraryItem>[];
            return CustomScrollView(slivers: [
              buildDuaDaywiseHubSliverAppBar(
                context: context,
                isUrdu: isUrdu,
                settings: settings,
                titleText: l.duaLibrary,
                subtitleText: l.duaLibrarySubtitle,
                heroIcon: Icons.local_library_rounded,
              ),
              if (!snap.hasData)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator(color: Appcolor.goldAccent)),
                )
              else
                SliverList(
                  delegate: SliverChildListDelegate([
                    for (final c in DuaLibraryService.categories)
                      _listCard(
                        context: context,
                        rtl: Directionality.of(context) == TextDirection.rtl,
                        leading: '${items.where((i) => i.category == c).length}',
                        title: libraryCategoryLabel(l, c),
                        onTap: () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => DuaLibraryCategoryScreen(category: c, items: items.where((i) => i.category == c).toList()),
                        )),
                      ),
                    const SizedBox(height: 40),
                  ]),
                ),
            ]);
          },
        ),
      );
    });
  }
}

class DuaLibraryCategoryScreen extends StatelessWidget {
  const DuaLibraryCategoryScreen({super.key, required this.category, required this.items});
  final String category;
  final List<LibraryItem> items;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Consumer<SettingsProvider>(builder: (context, settings, _) {
      final isUrdu = settings.language == 'ur';
      return Scaffold(
        backgroundColor: Appcolor.bg,
        body: CustomScrollView(slivers: [
          buildDuaDaywiseHubSliverAppBar(
            context: context,
            isUrdu: isUrdu,
            settings: settings,
            titleText: libraryCategoryLabel(l, category),
            subtitleText: l.duasCount(items.length),
            heroIcon: Icons.menu_book_rounded,
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                final it = items[i];
                final title = isUrdu && (it.nameUr?.trim().isNotEmpty ?? false) ? it.nameUr! : it.name;
                return _listCard(
                  context: context,
                  rtl: isUrdu && (it.nameUr?.trim().isNotEmpty ?? false),
                  leading: '${i + 1}',
                  title: title,
                  subtitle: it.nameAr,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DuaLibraryReaderScreen(item: it))),
                );
              },
              childCount: items.length,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ]),
      );
    });
  }
}

class DuaLibraryReaderScreen extends StatelessWidget {
  const DuaLibraryReaderScreen({super.key, required this.item});
  final LibraryItem item;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Consumer<SettingsProvider>(builder: (context, settings, _) {
      final isUrdu = settings.language == 'ur';
      final title = isUrdu && (item.nameUr?.trim().isNotEmpty ?? false) ? item.nameUr! : item.name;
      return Scaffold(
        backgroundColor: Appcolor.bg,
        appBar: AppBar(
          backgroundColor: Appcolor.bg,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Appcolor.brown800),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: isUrdu
                ? GoogleFonts.notoNastaliqUrdu(color: Appcolor.brown800, fontWeight: FontWeight.bold, fontSize: 18, height: 2.0)
                : GoogleFonts.playfairDisplay(color: Appcolor.brown800, fontWeight: FontWeight.bold, fontSize: 22),
          ),
          actions: [
            GestureDetector(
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
            ),
            const SizedBox(width: 4),
          ],
        ),
        body: FutureBuilder<List<LibraryRow>>(
          future: DuaLibraryService.instance.rows(item.id),
          builder: (context, snap) {
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator(color: Appcolor.goldAccent));
            }
            final rows = snap.data!;
            if (rows.isEmpty) return Center(child: Text(l.noData));
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
              itemCount: rows.length + 1,
              itemBuilder: (context, i) {
                if (i == rows.length) return _sourceCard(l, isUrdu);
                return _rowCard(rows[i], settings, isUrdu, l);
              },
            );
          },
        ),
      );
    });
  }

  Widget _rowCard(LibraryRow r, SettingsProvider settings, bool isUrdu, AppLocalizations l) {
    // Urdu is shown only where a sourced Urdu line exists; otherwise English.
    final showUrdu = isUrdu && r.urdu.trim().isNotEmpty;
    final tr = showUrdu ? r.urdu : r.english;
    return Container(
      margin: const EdgeInsets.only(top: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Appcolor.goldAccent.withOpacity(0.1)),
        boxShadow: [BoxShadow(color: Appcolor.brown800.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if ((r.heading ?? '').isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(color: Appcolor.goldAccent.withOpacity(0.08), borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
            child: Text(r.heading!, style: GoogleFonts.lato(fontSize: 12, fontWeight: FontWeight.bold, color: Appcolor.brown800, height: 1.4)),
          ),
        if ((r.instruction ?? '').isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Text(r.instruction!, style: GoogleFonts.lato(fontSize: 12, fontStyle: FontStyle.italic, color: Appcolor.brown600, height: 1.5)),
          ),
        if (r.arabic.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Text(r.arabic, textAlign: TextAlign.center, textDirection: TextDirection.rtl,
                style: TextStyle(fontFamily: 'AmiriQuran', fontSize: settings.arabicFontSize * 0.65, height: 2.2, color: Appcolor.brown800, fontWeight: FontWeight.bold)),
          ),
        if (settings.showTransliteration && r.transliteration.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(r.transliteration, textAlign: TextAlign.center, style: GoogleFonts.lato(fontSize: 12, fontStyle: FontStyle.italic, color: Appcolor.brown400, height: 1.5)),
          ),
        if (settings.showTranslation && tr.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: (showUrdu ? Appcolor.green700 : Appcolor.brown800).withOpacity(0.04),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: (showUrdu ? Appcolor.green700 : Appcolor.brown800).withOpacity(0.12)),
              ),
              child: Text(
                tr,
                textAlign: showUrdu ? TextAlign.right : TextAlign.left,
                textDirection: showUrdu ? TextDirection.rtl : TextDirection.ltr,
                style: showUrdu
                    ? GoogleFonts.notoNastaliqUrdu(fontSize: 14, color: Appcolor.green700, height: 2.1)
                    : GoogleFonts.lato(fontSize: 13, color: Appcolor.brown600, height: 1.7),
              ),
            ),
          ),
      ]),
    );
  }

  Widget _sourceCard(AppLocalizations l, bool isUrdu) {
    final lines = <String>[
      if (item.sourceRef != null) l.sourceLabel(item.sourceRef!),
      if (item.urduSources.isNotEmpty) l.urduSourceLabel('${item.urduSources.join(', ')}${item.urduSourcePage != null ? ' – ${item.urduSourcePage}' : ''}'),
    ];
    if (lines.isEmpty) return const SizedBox(height: 20);
    return Container(
      margin: const EdgeInsets.only(top: 18),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Appcolor.green700.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Appcolor.green700.withOpacity(0.12)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.verified_outlined, color: Appcolor.green700, size: 14),
          const SizedBox(width: 6),
          Text(l.sources, style: GoogleFonts.lato(fontSize: 11, fontWeight: FontWeight.bold, color: Appcolor.green700)),
        ]),
        const SizedBox(height: 6),
        for (final s in lines) Text(s, textDirection: TextDirection.ltr, style: GoogleFonts.lato(fontSize: 11, color: Appcolor.brown600, height: 1.5)),
      ]),
    );
  }
}
