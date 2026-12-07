import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:quran_app/models/quran_item.dart';
import 'package:quran_app/providers/quran_provider.dart';
import 'package:quran_app/providers/settings_provider.dart';
import 'package:quran_app/data/quran_translations.dart';
import 'package:quran_app/l10n/app_localizations.dart';
import 'package:quran_app/widgets/quran_translation_sheet.dart';
import 'package:quran_app/core/constants/juz_data.dart';
import 'package:quran_app/ad_manager/controller_ads.dart';

class JuzDetailScreen extends StatefulWidget {
  final int juzNumber;

  const JuzDetailScreen({super.key, required this.juzNumber});

  @override
  State<JuzDetailScreen> createState() => _JuzDetailScreenState();
}

class _JuzDetailScreenState extends State<JuzDetailScreen> {
  final ItemScrollController _itemScrollController = ItemScrollController();
  final ItemPositionsListener _itemPositionsListener =
      ItemPositionsListener.create();
  String? _lastLanguage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reloadIfNeeded());
  }

  String _translationKey(SettingsProvider s) =>
      '${s.quranTranslation.id}|${s.extraTranslationIds.join(',')}';

  /// Loads the juz for the current translation selection; when the
  /// translation changes the reader returns to the item that was on screen.
  void _reloadIfNeeded() {
    if (!mounted) return;
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    final key = _translationKey(settings);
    if (key == _lastLanguage) return;
    int? keepIndex;
    if (_lastLanguage != null) {
      final visible = _itemPositionsListener.itemPositions.value
          .where((p) => p.itemTrailingEdge > 0)
          .map((p) => p.index);
      if (visible.isNotEmpty) keepIndex = visible.reduce((a, b) => a < b ? a : b);
    }
    _lastLanguage = key;
    Provider.of<QuranProvider>(context, listen: false)
        .loadJuzDetail(widget.juzNumber,
            language: settings.quranTranslation.id,
            extraTranslations: settings.extraTranslationIds)
        .then((_) {
      if (!mounted || keepIndex == null) return;
      final idx = keepIndex;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _itemScrollController.isAttached) _itemScrollController.jumpTo(index: idx);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6E3), // Cream/Beige background
      // appBar: AppBar(
      //   title: Text(
      //     "Juz ${widget.juzNumber}",
      //     style: GoogleFonts.amiri(fontWeight: FontWeight.bold),
      //   ),
      //   centerTitle: true,
      //   backgroundColor: const Color(0xFFD4C4A8), // Light brown/gold
      //   elevation: 0,
      // ),
      floatingActionButton: Consumer<SettingsProvider>(
        builder: (context, settings, child) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FloatingActionButton.small(
                heroTag: "zoom_in_juz",
                onPressed: () {
                  //Provider.of<InterAdController>(context, listen: false).onTapped();
                  settings.updateFontSize(2.0);
                },
                backgroundColor: Theme.of(context).primaryColor,
                child: const Icon(Icons.add, color: Colors.white),
              ),
              const SizedBox(height: 8),
              FloatingActionButton.small(
                heroTag: "zoom_out_juz",
                onPressed: () {
                  //Provider.of<InterAdController>(context, listen: false).onTapped();
                  settings.updateFontSize(-2.0);
                },
                backgroundColor: Theme.of(context).primaryColor,
                child: const Icon(Icons.remove, color: Colors.white),
              ),
            ],
          );
        },
      ),
      body: SafeArea(
        child: Stack(
          children: [
            // Background Image
            Positioned.fill(
              child: Opacity(
                opacity: 0.2,
                child: Image.asset('assets/images/bg.jpg', fit: BoxFit.cover),
              ),
            ),

            // Content
            Consumer2<QuranProvider, SettingsProvider>(
              builder: (context, quran, settings, child) {
                if (quran.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.brown),
                  );
                }
                if (_lastLanguage != null && _lastLanguage != _translationKey(settings)) {
                  WidgetsBinding.instance.addPostFrameCallback((_) => _reloadIfNeeded());
                }
                final items = quran.currentJuzItems;

                if (items.isEmpty) {
                  return Center(child: Text(AppLocalizations.of(context).noVersesFound));
                }

                return Column(
                  children: [
                    Column(
                      children: [
                        Container(
                          color: const Color(0xFF4E342E), // Dark brown bar
                          padding: EdgeInsets.symmetric(
                            horizontal: 2,
                            vertical: 6,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                onPressed: () {
                                  Provider.of<InterAdController>(context, listen: false).onTapped();
                                  Navigator.pop(context);
                                },
                                icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
                              ),
                              Directionality(
                                textDirection: TextDirection.rtl,
                                child: Padding(
                                  padding: EdgeInsets.only(top: 5),
                                  child: Padding(
                                    padding: EdgeInsets.all(2.0),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'پارہ ${widget.juzNumber}',
                                          style: GoogleFonts.getFont(
                                            settings.arabicFont,
                                            fontSize: 25,
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xffffffff),
                                          ),
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          juzStartData[widget.juzNumber - 1].arabicName,
                                          style: GoogleFonts.getFont(
                                            settings.arabicFont,
                                            fontSize: 25,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xffffffff),
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  InkWell(
                                    onTap: () => showQuranTranslationSheet(context),
                                    child: Text(
                                      "(${[settings.quranTranslation.languageCode, ...settings.extraTranslationIds.map((e) => QuranTranslations.resolve(e).languageCode)].map((c) => c.toUpperCase()).join(' + ')})",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  SizedBox(
                                    height: 30,
                                    child: Switch(
                                      value: settings.showTranslation,
                                      onChanged: (val) {
                                        settings.toggleTranslation(val);
                                      },
                                      activeColor: Colors.amber,
                                      activeTrackColor: Colors.white24,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Expanded(
                      child: ScrollablePositionedList.separated(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        itemCount: items.length,
                        itemScrollController: _itemScrollController,
                        itemPositionsListener: _itemPositionsListener,
                        separatorBuilder: (context, index) =>
                            Divider(color: Colors.grey, thickness: 0.5, height: 1),
                        itemBuilder: (context, index) {
                          final item = items[index];

                          if (item is SurahHeaderItem) {
                            return Column(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(16.0),
                                  decoration: BoxDecoration(
                                      color: const Color(0xFFD4C4A8).withOpacity(0.3),
                                      image: const DecorationImage(
                                          image: AssetImage("assets/images/bismillah.png"),
                                          fit: BoxFit.cover)),
                                  width: double.infinity,
                                  child: Column(
                                    children: [
                                      Directionality(
                                        textDirection: TextDirection.rtl,
                                        child: Text(
                                          "سورة ${item.surahName}",
                                          style: GoogleFonts.getFont(
                                            settings.arabicFont,
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFF4E342E),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 20),
                                if (item.bismillah.isNotEmpty) ...[
                                  SizedBox(height: 8),
                                  Directionality(
                                    textDirection: TextDirection.rtl,
                                    child: Text(
                                      item.bismillah,
                                      style: GoogleFonts.getFont(
                                        settings.arabicFont,
                                        fontSize: 22,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            );
                          } else if (item is AyahItem) {
                            final ayah = item.ayah;
                            return Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Arabic Text with End of Ayah Symbol
                                  Directionality(
                                    textDirection: TextDirection.rtl,
                                    child: RichText(
                                      textAlign: TextAlign.center,
                                      text: TextSpan(
                                        children: [
                                          TextSpan(
                                            text: ayah.text,
                                            style: GoogleFonts.getFont(
                                              settings.arabicFont,
                                              fontSize: settings.arabicFontSize,
                                              color: Colors.black,
                                              height: 2,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          TextSpan(
                                            text: "  \u06DD${ayah.number}",
                                            style: GoogleFonts.getFont(
                                              settings.arabicFont,
                                              fontSize: settings.arabicFontSize,
                                              color: const Color(0xFFB8860B),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  // Translation Box
                                  if (settings.showTranslation && ayah.translation != null)
                                    Directionality(
                                      textDirection: settings.quranTranslation.rtl ? TextDirection.rtl : TextDirection.ltr,
                                      child: Text(
                                        ayah.translation!,
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.getFont(
                                          settings.translationFont,
                                          fontSize: settings.translationFontSize,
                                          color: const Color(0xFF4E342E),
                                          height: 1.6,
                                        ),
                                      ),
                                    ),
                                  if (settings.showTranslation)
                                    for (final extra in ayah.extraTranslations)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Directionality(
                                          textDirection: extra.rtl ? TextDirection.rtl : TextDirection.ltr,
                                          child: Text(
                                            extra.text,
                                            textAlign: TextAlign.center,
                                            style: GoogleFonts.getFont(
                                              settings.translationFont,
                                              fontSize: settings.translationFontSize,
                                              color: const Color(0xFF4E342E),
                                              height: 1.6,
                                            ),
                                          ),
                                        ),
                                      ),
                                ],
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
