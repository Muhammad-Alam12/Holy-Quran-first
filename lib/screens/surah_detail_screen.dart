import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:just_audio/just_audio.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:quran_app/models/surah.dart';
import 'package:quran_app/providers/quran_provider.dart';

import 'package:quran_app/providers/settings_provider.dart';
import 'package:quran_app/data/quran_translations.dart';
import 'package:quran_app/l10n/app_localizations.dart';
import 'package:quran_app/widgets/quran_translation_sheet.dart';
import 'package:quran_app/ad_manager/controller_ads.dart';

class SurahDetailScreen extends StatefulWidget {
  final Surah surah;
  final int? initialAyah;

  const SurahDetailScreen({super.key, required this.surah, this.initialAyah});

  @override
  State<SurahDetailScreen> createState() => _SurahDetailScreenState();
}

class _SurahDetailScreenState extends State<SurahDetailScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final ItemScrollController _itemScrollController = ItemScrollController();
  final ItemPositionsListener _itemPositionsListener = ItemPositionsListener.create();

  bool _isPlaying = false;
  bool _isLoadingAudio = false;
  bool _hasScrolled = false;
  String? _lastLanguage;

  @override
  void initState() {
    super.initState();
    // Initial load handled in didChangeDependencies
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reloadIfNeeded());
  }

  /// Translation key: primary Tanzil id + optional extra translations.
  String _translationKey(SettingsProvider s) =>
      '${s.quranTranslation.id}|${s.extraTranslationIds.join(',')}';

  /// (Re)loads the surah for the current translation selection. When only the
  /// translation changes, the reader returns to the ayah that was on screen,
  /// so changing translation never loses the reading position.
  void _reloadIfNeeded() {
    if (!mounted) return;
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    final key = _translationKey(settings);
    if (key == _lastLanguage) return;
    final bool languageChanged = _lastLanguage != null;
    int? keepIndex;
    if (languageChanged) {
      final visible = _itemPositionsListener.itemPositions.value
          .where((p) => p.itemTrailingEdge > 0)
          .map((p) => p.index);
      if (visible.isNotEmpty) keepIndex = visible.reduce((a, b) => a < b ? a : b);
    }
    _lastLanguage = key;

    Provider.of<QuranProvider>(context, listen: false).loadSurahDetail(
      widget.surah.id,
      language: settings.quranTranslation.id,
      extraTranslations: settings.extraTranslationIds,
      forceReload: languageChanged,
    ).then((_) {
      if (!mounted) return;
      if (keepIndex != null) {
        final idx = keepIndex;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _itemScrollController.isAttached) _itemScrollController.jumpTo(index: idx);
        });
      } else if (widget.initialAyah != null && !_hasScrolled) {
        // Scroll to initial ayah if needed
        _scrollToAyah(widget.initialAyah!);
        _hasScrolled = true;
      }
    });
  }

  void _scrollToAyah(int ayahNumber) {
     final provider = Provider.of<QuranProvider>(context, listen: false);
     final index = provider.currentSurahAyahs.indexWhere((a) => a.number == ayahNumber);
     if (index != -1 && _itemScrollController.isAttached) {
       // Offset by 1 if Bismillah is shown (Surah != 9)
       // Actually, Surah 1 (Fatihah) has Bismillah as Ayah 1, so we might duplicate it if we aren't careful.
       // But standard text usually treats it as verse 1.
       // Let's check if we are adding a header.
       int offset = (widget.surah.id != 9 && widget.surah.id != 1) ? 1 : 0;
       _itemScrollController.jumpTo(index: index + offset);
     }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _toggleAudio() async {
    if (_isPlaying || _isLoadingAudio) {
      // If playing or loading, stop/pause it
      await _audioPlayer.stop();
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _isLoadingAudio = false;
        });
      }
    } else {
      setState(() {
        _isLoadingAudio = true;
      });
      try {
        String surahId = widget.surah.id.toString().padLeft(3, '0');
        await _audioPlayer.setUrl('https://server8.mp3quran.net/afs/$surahId.mp3');
        
        if (!mounted) return;
        
        await _audioPlayer.play();
        
        if (mounted) {
          setState(() {
            _isPlaying = true;
            _isLoadingAudio = false;
          });
        }

        _audioPlayer.playerStateStream.listen((state) {
          if (mounted && state.processingState == ProcessingState.completed) {
            setState(() {
              _isPlaying = false;
            });
          }
        });

      } catch (e) {
        if (mounted) {
          setState(() {
            _isLoadingAudio = false;
            _isPlaying = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context).errorPlayingAudio('$e'))),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6E3), // Cream/Beige background
      appBar: AppBar(
        toolbarHeight: 50,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: 24),
          onPressed: () {
            Provider.of<InterAdController>(context, listen: false).onTapped();
            Navigator.of(context).pop();
          },
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFD4C4A8), // Light brown/gold
        elevation: 0,
        actions: [
          IconButton(
            icon: _isLoadingAudio
              ? Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: const CircularProgressIndicator(color: Colors.brown, strokeWidth: 2)
                    ),
                    Icon(Icons.stop, size: 14, color: Colors.brown[800]),
                  ],
                )
              : Icon(_isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled, color: Colors.brown[800], size: 32),
            onPressed: () {
              Provider.of<InterAdController>(context, listen: false).onTapped();
              _toggleAudio(); // Always allow toggle (to stop/cancel)
            },
          ),
        ],
      ),
      floatingActionButton: Consumer<SettingsProvider>(
        builder: (context, settings, child) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FloatingActionButton.small(
                heroTag: "zoom_in",
                onPressed: () {
                  Provider.of<InterAdController>(context, listen: false).onTapped();
                  settings.updateFontSize(2.0);
                },
                backgroundColor: Theme.of(context).primaryColor,
                child: Icon(Icons.add, color: Colors.white, size: 20),
              ),
              SizedBox(height: 8),
              FloatingActionButton.small(
                heroTag: "zoom_out",
                onPressed: () {
                  Provider.of<InterAdController>(context, listen: false).onTapped();
                  settings.updateFontSize(-2.0);
                },
                backgroundColor: Theme.of(context).primaryColor,
                child: Icon(Icons.remove, color: Colors.white, size: 20),
              ),
            ],
          );
        },
      ),
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Opacity(
              opacity: 0.2,
              child: Image.asset(
                'assets/images/bg.jpg',
                fit: BoxFit.cover,
              ),
            ),
          ),

          // Content
          Consumer2<QuranProvider, SettingsProvider>(
            builder: (context, quran, settings, child) {
              if (quran.isLoading) {
                return const Center(child: CircularProgressIndicator(color: Colors.brown));
              }
              if (_lastLanguage != null && _lastLanguage != _translationKey(settings)) {
                WidgetsBinding.instance.addPostFrameCallback((_) => _reloadIfNeeded());
              }
              final ayahs = quran.currentSurahAyahs;

              if (ayahs.isEmpty) {
                 return Center(child: Text(AppLocalizations.of(context).noVersesFound));
              }

               // Check if we should show Bismillah
               final bool showBismillah = widget.surah.id != 9 && widget.surah.id != 1;
               final int itemCount = ayahs.length + (showBismillah ? 1 : 0);

               return Column(
                 children: [
                // Quick Toggle for Translation
                Container(
                  color: const Color(0xFF4E342E), // Dark brown bar
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Translation Toggle
                      Row(
                        children: [
                          // v1.1.0: tap the language code to choose translation(s).
                          InkWell(
                            onTap: () => showQuranTranslationSheet(context),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Text(
                                "(${[settings.quranTranslation.languageCode, ...settings.extraTranslationIds.map((e) => QuranTranslations.resolve(e).languageCode)].map((c) => c.toUpperCase()).join(' + ')})",
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)
                               ),
                            ),
                          ),
                          SizedBox(width: 8),
                          Switch(
                            value: settings.showTranslation,
                            onChanged: (val) {
                              settings.toggleTranslation(val);
                            },
                            activeColor: Colors.amber,
                            activeTrackColor: Colors.white24,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ScrollablePositionedList.separated(
                   padding: EdgeInsets.symmetric(vertical: 2),
                   itemCount: itemCount,
                   itemScrollController: _itemScrollController,
                   itemPositionsListener: _itemPositionsListener,
                   separatorBuilder: (context, index) => Divider(color: Colors.grey, thickness: 0.5),
                   itemBuilder: (context, index) {
                     if (showBismillah && index == 0) {
                        return Container(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          width: double.infinity,
                          decoration: BoxDecoration(
                            image: const DecorationImage(image: AssetImage("assets/images/bismillah.png"), fit: BoxFit.cover),
                            color: const Color(0xFFF9F1E0),
                            border: Border(bottom: BorderSide(color: Colors.brown.withOpacity(0.2))),
                          ),
                          child: Center(
                            child: Image.asset(
                              'assets/images/bismillah1.png',
                              height: 50,
                              errorBuilder: (context, error, stackTrace) {
                                return Text(
                                  "بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ",
                                  style: GoogleFonts.getFont(
                                    settings.arabicFont,
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                     }

                     final finalIndex = showBismillah ? index - 1 : index;
                     final ayah = ayahs[finalIndex];
                    final isHighlighted = widget.initialAyah == ayah.number;

                    return Container(
                      color: isHighlighted ? const Color(0xFFEFE6D5) : Colors.transparent, // Highlight color
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                                      fontSize: settings.arabicFontSize, // Dynamic size
                                      color: Colors.black,
                                      height: 2,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  TextSpan(
                                    text: "  \u06DD${ayah.number}",
                                    style: GoogleFonts.getFont(
                                      settings.arabicFont,
                                      fontSize: settings.arabicFontSize, // Dynamic size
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
                            Column(
                              children: [
                                Directionality(
                                  textDirection: settings.quranTranslation.rtl ? TextDirection.rtl : TextDirection.ltr,
                                  child: Text(
                                    ayah.translation!,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.getFont(
                                      settings.translationFont,
                                      fontSize: settings.translationFontSize, // Dynamic size
                                      color: const Color(0xFF4E342E),
                                      height: 1.6,
                                    ),
                                  ),
                                ),
                                for (final extra in ayah.extraTranslations) ...[
                                  SizedBox(height: 6),
                                  Directionality(
                                    textDirection: extra.rtl ? TextDirection.rtl : TextDirection.ltr,
                                    child: Text(
                                      extra.text,
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.getFont(
                                        settings.translationFont,
                                        fontSize: settings.translationFontSize, // Dynamic size
                                        color: const Color(0xFF4E342E),
                                        height: 1.6,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                        ],
                      ),
                    );
                  },
                               ),
               ),
            ],
          );
        },
      ),
    ],
  ),
);
  }
}
