import 'package:quran_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:quran_app/models/daily_dua.dart';
import 'package:quran_app/providers/dua2_provider.dart';
import 'package:quran_app/providers/settings_provider.dart';
import 'package:quran_app/rescoures/appcolor.dart';
import 'package:quran_app/widgets/dua_daywise_chrome.dart';

// ─────────────────────────────────────────────
// 103 Duas List Screen
// ─────────────────────────────────────────────
class DailyDuas101Screen extends StatefulWidget {
  const DailyDuas101Screen({super.key});

  @override
  State<DailyDuas101Screen> createState() => _DailyDuas101ScreenState();
}

class _DailyDuas101ScreenState extends State<DailyDuas101Screen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Consumer2<Dua2Provider, SettingsProvider>(
      builder: (context, duaProvider, settings, _) {
        final isUrdu = settings.language == 'ur';

        final hubTitle = isUrdu ? 'متفرق دعائیں (۱۰۳)' : '103 Supplications';

        if (duaProvider.isLoading) {
          return Scaffold(
            backgroundColor: Appcolor.bg,
            body: CustomScrollView(
              slivers: [
                buildDuaDaywiseHubSliverAppBar(
                  context: context,
                  isUrdu: isUrdu,
                  settings: settings,
                  titleText: hubTitle,
                  heroIcon: Icons.format_list_numbered,
                ),
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator(color: Appcolor.goldAccent)),
                ),
              ],
            ),
          );
        }

        final collection = duaProvider.dailyDuas;
        if (collection == null) {
          return Scaffold(
            backgroundColor: Appcolor.bg,
            body: CustomScrollView(
              slivers: [
                buildDuaDaywiseHubSliverAppBar(
                  context: context,
                  isUrdu: isUrdu,
                  settings: settings,
                  titleText: hubTitle,
                  heroIcon: Icons.format_list_numbered,
                ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(
                      isUrdu ? 'دعائیں لوڈ نہیں ہوئیں' : AppLocalizations.of(context).failedToLoadDuas,
                      style: GoogleFonts.lato(color: Appcolor.brown400),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        final descriptionText = (isUrdu ? collection.description : collection.descriptionEnglish).trim();

        final items = collection.sections.where((d) {
          if (_query.isEmpty) return true;
          return d.title.toLowerCase().contains(_query.toLowerCase()) ||
              d.titleUrdu.contains(_query) ||
              d.number.contains(_query);
        }).toList();

        return Scaffold(
          backgroundColor: Appcolor.bg,
          body: CustomScrollView(
            slivers: [
              buildDuaDaywiseHubSliverAppBar(
                context: context,
                isUrdu: isUrdu,
                settings: settings,
                titleText: hubTitle,
                descriptionText: descriptionText.isEmpty ? null : descriptionText,
                heroIcon: Icons.format_list_numbered,
              ),
              SliverToBoxAdapter(child: _buildSearchBar(isUrdu)),
              if (items.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(
                      isUrdu ? 'کوئی دعا نہیں ملی' : AppLocalizations.of(context).noDuasFound,
                      style: GoogleFonts.lato(color: Appcolor.brown400),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _buildDuaCard(context, items[index], isUrdu),
                      childCount: items.length,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchBar(bool isUrdu) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
        onChanged: (v) => setState(() => _query = v),
        decoration: InputDecoration(
          hintText: isUrdu ? 'دعا تلاش کریں...' : AppLocalizations.of(context).searchDuas,
          hintTextDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
          prefixIcon: const Icon(Icons.search, color: Appcolor.goldAccent),
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                const BorderSide(color: Appcolor.goldAccent, width: 1.2),
          ),
        ),
      ),
    );
  }

  Widget _buildDuaCard(BuildContext context, DailyDuaItem item, bool isUrdu) {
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
                item.number,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
          ),
          title: Text(
            isUrdu ? item.effectiveTitleUrdu : item.title,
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
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => DailyDuaDetailScreen(item: item)),
            );
          },
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Dua Detail Screen — shows Arabic + BOTH translations
// ─────────────────────────────────────────────
class DailyDuaDetailScreen extends StatelessWidget {
  final DailyDuaItem item;
  const DailyDuaDetailScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        final isUrdu = settings.language == 'ur';
        final barTitle = isUrdu ? item.effectiveTitleUrdu : item.title;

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
                  ? GoogleFonts.notoNastaliqUrdu(
                      color: Appcolor.brown800,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      height: 2.0,
                    )
                  : GoogleFonts.playfairDisplay(
                      color: Appcolor.brown800,
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
            ),
            actions: [
              _dailyDuaDetailLangChip(isUrdu, settings),
              const SizedBox(width: 4),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
            child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Main arabic
                      if (item.arabicText?.isNotEmpty ?? false)
                        _buildArabicCard(item.arabicText!),
                      // Primary Urdu translation
                      if (item.arabicText?.isNotEmpty ?? false)
                        _buildBothTranslations(
                          urdu: item.urduTranslation,
                          english: item.englishTranslation,
                          isUrdu: isUrdu,
                        ),

                      // arabic_text_1 + 2
                      if (item.arabicText1?.isNotEmpty ?? false) ...[
                        _buildSubtitleLabel(
                          isUrdu
                              ? (item.subsections.isNotEmpty
                                  ? item.subsections[0].subtitleUrdu
                                  : null)
                              : (item.subsections.isNotEmpty
                                  ? item.subsections[0].subtitle
                                  : null),
                          isUrdu,
                        ),
                        _buildArabicCard(item.arabicText1!),
                        _buildBothTranslations(
                          urdu: item.urduTranslation1,
                          english: item.englishTranslation1,
                          isUrdu: isUrdu,
                        ),
                        const SizedBox(height: 8),
                      ],
                      if (item.arabicText2?.isNotEmpty ?? false) ...[
                        _buildSubtitleLabel(
                          isUrdu
                              ? (item.subsections.length > 1
                                  ? item.subsections[1].subtitleUrdu
                                  : null)
                              : (item.subsections.length > 1
                                  ? item.subsections[1].subtitle
                                  : null),
                          isUrdu,
                        ),
                        _buildArabicCard(item.arabicText2!),
                        _buildBothTranslations(
                          urdu: item.urduTranslation2,
                          english: item.englishTranslation2,
                          isUrdu: isUrdu,
                        ),
                        const SizedBox(height: 8),
                      ],
                      // Subsections (multi-part duas)
                      if (item.subsections.isNotEmpty &&
                          item.arabicText1 == null) ...[
                        for (final sub in item.subsections) ...[
                          _buildSubtitleLabel(
                            isUrdu ? sub.subtitleUrdu : sub.subtitle,
                            isUrdu,
                          ),
                          if (sub.arabicText?.isNotEmpty ?? false)
                            _buildArabicCard(sub.arabicText!),
                          _buildBothTranslations(
                            urdu: sub.urduTranslation,
                            english: sub.englishTranslation,
                            isUrdu: isUrdu,
                          ),
                          const SizedBox(height: 8),
                        ],
                      ],

                      const SizedBox(height: 8),

                      // Importance (both)
                      if (_hasText(item.importanceUrdu) ||
                          _hasText(item.importanceEnglish))
                        _buildDualInfoCard(
                          icon: Icons.star_outline,
                          iconColor: const Color(0xFFF9A825),
                          labelUr: 'اہمیت',
                          labelEn: AppLocalizations.of(context).importance,
                          textUrdu: item.importanceUrdu,
                          textEnglish: item.importanceEnglish,
                          isUrdu: isUrdu,
                        ),
                      // Instructions (both)
                      if (_hasText(item.effectiveInstructionsUrdu) ||
                          _hasText(item.effectiveInstructionsEnglish))
                        _buildDualInfoCard(
                          icon: Icons.info_outline,
                          iconColor: Appcolor.goldAccent,
                          labelUr: 'ہدایات',
                          labelEn: AppLocalizations.of(context).instructions,
                          textUrdu: item.effectiveInstructionsUrdu,
                          textEnglish: item.effectiveInstructionsEnglish,
                          isUrdu: isUrdu,
                        ),
                      // Source (both)
                      // if (_hasText(item.sourceUrdu) ||
                      //     _hasText(item.sourceEnglish))
                      //   _buildDualInfoCard(
                      //     icon: Icons.verified_outlined,
                      //     iconColor: Appcolor.green700,
                      //     labelUr: 'ماخذ',
                      //     labelEn: 'Source',
                      //     textUrdu: item.sourceUrdu,
                      //     textEnglish: item.sourceEnglish,
                      //     isUrdu: isUrdu,
                      //   ),
                      // Benefits
                      if (item.benefitsUrdu.isNotEmpty ||
                          item.benefitsEnglish.isNotEmpty)
                        _buildBenefitsList(
                            item.benefitsUrdu, item.benefitsEnglish, isUrdu),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _dailyDuaDetailLangChip(bool isUrdu, SettingsProvider settings) {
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
            Text(
              isUrdu ? 'EN' : 'اردو',
              style: GoogleFonts.lato(color: Appcolor.brown800, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  bool _hasText(String? s) => s != null && s.isNotEmpty;

  Widget _buildArabicCard(String arabic) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Appcolor.goldAccent.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: Appcolor.brown800.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        arabic,
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        style: const TextStyle(
          fontFamily: 'AmiriQuran',
          fontSize: 22,
          height: 2.2,
          color: Appcolor.brown800,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildSubtitleLabel(String? label, bool isUrdu) {
    if (label == null || label.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          const SizedBox(
            width: 24,
            child: Divider(color: Appcolor.goldAccent, thickness: 0.8),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              label,
              textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
              style: GoogleFonts.lato(
                fontSize: 12,
                color: Appcolor.goldAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Expanded(
            child: Divider(color: Appcolor.goldAccent, thickness: 0.8),
          ),
        ],
      ),
    );
  }

  /// Shows BOTH Urdu and English translations stacked
  Widget _buildBothTranslations({String? urdu, String? english, required bool isUrdu}) {
    if (isUrdu && !_hasText(urdu)) return const SizedBox.shrink();
    if (!isUrdu && !_hasText(english)) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Appcolor.green700.withOpacity(0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Appcolor.green700.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isUrdu) ...[
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Appcolor.green700.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'اردو',
                    style: GoogleFonts.notoNastaliqUrdu(
                      fontSize: 10,
                      color: Appcolor.green700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              urdu!,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: GoogleFonts.notoNastaliqUrdu(
                fontSize: 15,
                color: Appcolor.green700,
                height: 2.1,
              ),
            ),
          ] else ...[
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Appcolor.brown800.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'English',
                    style: GoogleFonts.lato(
                      fontSize: 10,
                      color: Appcolor.brown600,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              english!,
              textAlign: TextAlign.left,
              textDirection: TextDirection.ltr,
              style: GoogleFonts.lato(
                fontSize: 14,
                color: Appcolor.brown600,
                height: 1.7,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDualInfoCard({
    required IconData icon,
    required Color iconColor,
    required String labelUr,
    required String labelEn,
    String? textUrdu,
    String? textEnglish,
    required bool isUrdu,
  }) {
    if (isUrdu && !_hasText(textUrdu)) return const SizedBox.shrink();
    if (!isUrdu && !_hasText(textEnglish)) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: iconColor.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header with icon
          Row(
            textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
            children: [
              Icon(icon, color: iconColor, size: 18),
              const SizedBox(width: 8),
              Text(
                isUrdu ? labelUr : labelEn,
                style: GoogleFonts.lato(
                  color: iconColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (isUrdu)
            Text(
              textUrdu!,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: GoogleFonts.notoNastaliqUrdu(
                fontSize: 13,
                color: Appcolor.brown600,
                height: 2.0,
              ),
            )
          else
            Text(
              textEnglish!,
              textAlign: TextAlign.left,
              textDirection: TextDirection.ltr,
              style: GoogleFonts.lato(
                fontSize: 13,
                color: Appcolor.brown600,
                height: 1.6,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBenefitsList(
      List<String> benefitsUrdu, List<String> benefitsEnglish, bool isUrdu) {
    if (isUrdu && benefitsUrdu.isEmpty) return const SizedBox.shrink();
    if (!isUrdu && benefitsEnglish.isEmpty) return const SizedBox.shrink();

    final benefits = isUrdu ? benefitsUrdu : benefitsEnglish;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Appcolor.goldAccent.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
            children: [
              const Icon(Icons.card_giftcard,
                  color: Appcolor.goldAccent, size: 18),
              const SizedBox(width: 8),
              Text(
                isUrdu ? 'فوائد' : 'Benefits',
                style: GoogleFonts.lato(
                  color: Appcolor.goldAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final b in benefits)
            _buildBulletItem(b, isUrdu: isUrdu),
        ],
      ),
    );
  }

  Widget _buildBulletItem(String text, {required bool isUrdu}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 7,
            height: 7,
            margin: const EdgeInsets.only(top: 5, right: 10, left: 4),
            decoration: const BoxDecoration(
              color: Appcolor.goldAccent,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Text(
              text,
              textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
              style: isUrdu
                  ? GoogleFonts.notoNastaliqUrdu(
                      fontSize: 13,
                      color: Appcolor.brown600,
                      height: 2.0,
                    )
                  : GoogleFonts.lato(
                      fontSize: 13,
                      color: Appcolor.brown600,
                      height: 1.6,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
