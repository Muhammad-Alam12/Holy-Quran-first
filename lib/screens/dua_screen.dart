import 'package:quran_app/screens/dua_library_screen.dart';
import 'package:quran_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quran_app/models/dua.dart';
import 'package:quran_app/providers/dua2_provider.dart';
import 'package:quran_app/providers/quran_provider.dart';
import 'package:quran_app/providers/settings_provider.dart';
import 'package:quran_app/rescoures/appcolor.dart';
import 'package:quran_app/screens/daily_duas_screen.dart';
import 'package:quran_app/screens/taqeebat_screen.dart';
import 'package:quran_app/screens/daywise_dua_screen.dart';
import 'package:quran_app/screens/famous_duas_screen.dart';
import 'package:quran_app/widgets/dua_daywise_chrome.dart';

/// App bar title for classic dua categories (tags stay English for filtering).
String duaCategoryScreenTitle(String categoryKey, bool isFavoriteView, bool urdu) {
  if (isFavoriteView) return urdu ? 'پسندیدہ' : 'Favorites';
  const map = {
    'Daily Dua': 'روزانہ دعائیں',
    'Dua Nabi': 'دعائے نبی',
    'Ziyarat': 'زیارتیں',
    'Other Important Duas': 'دیگر اہم دعائیں',
  };
  if (urdu) return map[categoryKey] ?? categoryKey;
  return categoryKey;
}

// ─── Design Tokens ───────────────────────────────────────────────
class _DuaColors {
  static const cream = Color(0xFFFDF8F0);
  static const parchment = Color(0xFFF5EDD8);
  static const gold = Color(0xFFB8860B);
  static const goldLight = Color(0xFFD4A843);
  static const goldGlow = Color(0xFFFFD97D);
  static const teal = Color(0xFF1A6B5A);
  static const tealLight = Color(0xFF2E8B73);
  static const brown900 = Color(0xFF2C1A0E);
  static const brown700 = Color(0xFF5D3A1A);
  static const brown400 = Color(0xFF9E7349);
  static const brown200 = Color(0xFFD4B896);
  static const white = Colors.white;
  static const shadow = Color(0x22000000);
}

class DuaScreen extends StatefulWidget {
  const DuaScreen({super.key});

  @override
  State<DuaScreen> createState() => _DuaScreenState();
}

class _DuaScreenState extends State<DuaScreen> with SingleTickerProviderStateMixin {
  String searchQuery = '';
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<QuranProvider>(context, listen: false).loadDuas();
      Provider.of<Dua2Provider>(context, listen: false).loadAll();
    });
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<QuranProvider, SettingsProvider, Dua2Provider>(
      builder: (context, provider, settings, dua2Provider, _) {
        final isUrdu = settings.language == 'ur';
        final allDuas = provider.duas;
        final q = searchQuery.trim();
        final ql = q.toLowerCase();
        final filteredDuas = q.isEmpty
            ? <Dua>[]
            : allDuas.where((d) {
          if (d.title.toLowerCase().contains(ql)) return true;
          final tu = d.titleUr?.toLowerCase();
          if (tu != null && tu.contains(ql)) return true;
          if (d.arabicTitle?.contains(q) ?? false) return true;
          return d.localizedTitleUrdu().contains(q);
        }).toList();

        return Scaffold(
          backgroundColor: _DuaColors.cream,
          body: FadeTransition(
            opacity: _fadeAnim,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildSliverHeader(isUrdu, settings),
                SliverToBoxAdapter(child: _buildSearchBar(isUrdu)),
                if (q.isNotEmpty && filteredDuas.isEmpty)
                  _buildEmptySearch(isUrdu)
                else if (q.isNotEmpty)
                  _buildSearchResults(filteredDuas, isUrdu)
                else
                  _buildMainContent(context, provider, isUrdu, dua2Provider),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Sliver Header ───────────────────────────────────────────────
  Widget _buildSliverHeader(bool isUrdu, SettingsProvider settings) {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      stretch: true,
      backgroundColor: _DuaColors.brown900,
      surfaceTintColor: Colors.transparent,
      leading:  Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: IconButton(onPressed: (){
          Navigator.pop(context);

        }, icon: Icon(Icons.arrow_back_ios, color: Colors.white,)),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
          child: _LangToggle(isUrdu: isUrdu, onToggle: () => settings.setLanguage(isUrdu ? 'en' : 'ur')),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground],
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Layered gradient background
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1A0A00), Color(0xFF3B1F0D), Color(0xFF5D3A1A)],
                ),
              ),
            ),
            // Geometric Islamic pattern overlay
            CustomPaint(painter: _IslamicPatternPainter()),
            // Gold shimmer at bottom edge
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 3,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.transparent, _DuaColors.goldLight, Colors.transparent],
                  ),
                ),
              ),
            ),
            // Content
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: _DuaColors.gold.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _DuaColors.goldLight.withOpacity(0.4)),
                          ),
                          child: const Icon(Icons.menu_book_rounded, color: _DuaColors.goldLight, size: 22),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isUrdu ? 'مقدس دعائیں' : AppLocalizations.of(context).holyDuas,
                              style: GoogleFonts.playfairDisplay(
                                color: _DuaColors.goldGlow,
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                            ),
                            Text(
                              isUrdu ? 'مجموعے اور کلاسک دعائیں' : AppLocalizations.of(context).duasSubtitle,
                              style: GoogleFonts.lato(
                                color: _DuaColors.brown200.withOpacity(0.8),
                                fontSize: 12,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ],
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

  // ── Search Bar ──────────────────────────────────────────────────
  Widget _buildSearchBar(bool isUrdu) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: _DuaColors.brown400.withOpacity(0.12), blurRadius: 16, offset: const Offset(0, 4)),
          ],
        ),
        child: TextField(
          controller: _searchCtrl,
          textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
          onChanged: (v) => setState(() => searchQuery = v),
          style: isUrdu
              ? GoogleFonts.notoNastaliqUrdu(fontSize: 16, color: _DuaColors.brown900, height: 2.0)
              : GoogleFonts.lato(fontSize: 15, color: _DuaColors.brown900),
          decoration: InputDecoration(
            hintText: isUrdu ? '🔍  دعا تلاش کریں...' : AppLocalizations.of(context).searchDuasTitles,
            hintTextDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
            hintStyle: GoogleFonts.lato(color: _DuaColors.brown400, fontSize: 14),
            prefixIcon: const Padding(
              padding: EdgeInsets.only(left: 16, right: 8),
              child: Icon(Icons.search_rounded, color: _DuaColors.gold, size: 22),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 0),
            suffixIcon: searchQuery.isNotEmpty
                ? IconButton(
              icon: const Icon(Icons.close_rounded, color: _DuaColors.brown400, size: 18),
              onPressed: () {
                _searchCtrl.clear();
                setState(() => searchQuery = '');
              },
            )
                : null,
            filled: false,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
      ),
    );
  }

  // ── Empty Search ────────────────────────────────────────────────
  Widget _buildEmptySearch(bool isUrdu) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 56, color: _DuaColors.brown200),
            const SizedBox(height: 16),
            Text(
              isUrdu ? 'کوئی دعا نہیں ملی' : AppLocalizations.of(context).noDuasFound,
              style: GoogleFonts.lato(color: _DuaColors.brown400, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  // ── Search Results ──────────────────────────────────────────────
  Widget _buildSearchResults(List<Dua> duas, bool isUrdu) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
              (ctx, i) => _SearchResultTile(dua: duas[i], index: i, isUrdu: isUrdu),
          childCount: duas.length,
        ),
      ),
    );
  }

  // ── Main Content ────────────────────────────────────────────────
  Widget _buildMainContent(BuildContext ctx, QuranProvider provider, bool isUrdu, Dua2Provider dua2) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 48),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          _SectionLabel(text: isUrdu ? 'مجموعہ دعائیں' : AppLocalizations.of(ctx).duaCollections),
          const SizedBox(height: 12),

          // Featured collection cards
          _FeaturedCard(
            icon: Icons.library_books_outlined,
            gradient: const LinearGradient(
              colors: [Color(0xFF6A1B9A), Color(0xFF4A148C)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            titleEn: AppLocalizations.of(ctx).supplications,
            titleUr: 'متفرق دعائیں (۱۰۳)',
            subtitleEn: AppLocalizations.of(ctx).duasForEveryOccasion,
            subtitleUr: 'مختلف مواقع کے لئے دعائیں',
            badge: '${dua2.dailyDuas?.sections.length ?? 0}',
            isUrdu: isUrdu,
            onTap: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => const DailyDuas101Screen())),
          ),

          _FeaturedCard(
            icon: Icons.self_improvement_rounded,
            gradient: const LinearGradient(
              colors: [Color(0xFF0D47A1), Color(0xFF1565C0)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            titleEn: AppLocalizations.of(ctx).taqeebatNamaz,
            titleUr: 'تعقیبات نماز',
            subtitleEn: AppLocalizations.of(ctx).postPrayerSupplications,
            subtitleUr: 'نمازوں کے بعد کی دعائیں',
            badge: '${dua2.taqeebatList.length}',
            isUrdu: isUrdu,
            onTap: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => const TaqeebatNamazScreen())),
          ),

          if (dua2.daywiseDuas != null)
            _FeaturedCard(
              icon: Icons.calendar_month_rounded,
              gradient: const LinearGradient(
                colors: [Color(0xFFBF360C), Color(0xFFE64A19)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              titleEn: AppLocalizations.of(ctx).daywiseDuas,
              titleUr: 'ہفتے کے دنوں کی دعائیں',
              subtitleEn: AppLocalizations.of(ctx).weeklySupplications,
              subtitleUr: 'ہر دن کے لیے مخصوص دعائیں',
              badge: '7',
              isUrdu: isUrdu,
              onTap: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => const DaywiseDuaScreen())),
            ),

          _FeaturedCard(
            icon: Icons.auto_awesome_rounded,
            gradient: const LinearGradient(
              colors: [Color(0xFF004D40), Color(0xFF00695C)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            titleEn: AppLocalizations.of(ctx).famousDuas,
            titleUr: 'مشہور دعائیں',
            subtitleEn: AppLocalizations.of(ctx).famousDuasSubtitle,
            subtitleUr: 'کمیل، ندبہ، جوشن اور دیگر',
            badge: '${dua2.otherDuas.length}',
            isUrdu: isUrdu,
            onTap: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => const FamousDuasScreen())),
          ),

          // v1.1.0: Duas, Ziyarat & Sahifa library imported from the reference app.
          _FeaturedCard(
            icon: Icons.local_library_rounded,
            gradient: const LinearGradient(
              colors: [Color(0xFF5D4037), Color(0xFF3E2723)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            titleEn: AppLocalizations.of(ctx).duaLibrary,
            titleUr: 'مفاتیح لائبریری',
            subtitleEn: AppLocalizations.of(ctx).duaLibrarySubtitle,
            subtitleUr: 'دعائیں، زیارات اور صحیفہ – عربی، اردو، انگریزی',
            badge: '418',
            isUrdu: isUrdu,
            onTap: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => const DuaLibraryScreen())),
          ),

          const SizedBox(height: 8),
          _SectionLabel(text: isUrdu ? 'دیگر دعائیں' : AppLocalizations.of(ctx).otherDuas),
          const SizedBox(height: 12),

          // Horizontal quick-access row
          _QuickAccessRow(
            items: [
              _QuickItem(
                icon: Icons.favorite_rounded,
                color: const Color(0xFFE53935),
                labelEn: AppLocalizations.of(ctx).favorites,
                labelUr: 'پسندیدہ',
                count: provider.favoriteDuaSlugs.length,
                onTap: () => Navigator.push(ctx, MaterialPageRoute(
                  builder: (_) => const DuaListScreen(category: '', isFavoriteView: true),
                )),
              ),
              // _QuickItem(
              //   icon: Icons.wb_sunny_outlined,
              //   color: const Color(0xFFF57F17),
              //   labelEn: 'Daily',
              //   labelUr: 'روزانہ',
              //   count: provider.duas.where((d) => d.tags.contains('Daily Dua')).length,
              //   onTap: () => Navigator.push(ctx, MaterialPageRoute(
              //     builder: (_) => const DuaListScreen(category: 'Daily Dua'),
              //   )),
              // ),
            ],
            isUrdu: isUrdu,
          ),

          const SizedBox(height: 10),

          // Classic list cards
          _ClassicListCard(
            icon: Icons.auto_awesome,
            color: _DuaColors.gold,
            labelEn: AppLocalizations.of(ctx).duaNabi,
            labelUr: 'دعائے نبی',
            count: provider.duas.where((d) => d.tags.contains('Dua Nabi')).length,
            isUrdu: isUrdu,
            onTap: () => Navigator.push(ctx, MaterialPageRoute(
              builder: (_) => const DuaListScreen(category: 'Dua Nabi'),
            )),
          ),
          _ClassicListCard(
            icon: Icons.place_rounded,
            color: const Color(0xFF2E7D32),
            labelEn: AppLocalizations.of(ctx).ziyarat,
            labelUr: 'زیارتیں',
            count: provider.duas.where((d) => d.tags.contains('Ziyarat')).length,
            isUrdu: isUrdu,
            onTap: () => Navigator.push(ctx, MaterialPageRoute(
              builder: (_) => const DuaListScreen(category: 'Ziyarat'),
            )),
          ),
          _ClassicListCard(
            icon: Icons.menu_book_rounded,
            color: const Color(0xFF4E342E),
            labelEn: AppLocalizations.of(ctx).otherImportant,
            labelUr: 'دیگر اہم دعائیں',
            count: provider.duas.where((d) => d.tags.contains('Other Important Duas')).length,
            isUrdu: isUrdu,
            onTap: () => Navigator.push(ctx, MaterialPageRoute(
              builder: (_) => const DuaListScreen(category: 'Other Important Duas'),
            )),
          ),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// COMPONENTS
// ─────────────────────────────────────────────────────────────────

class _LangToggle extends StatelessWidget {
  final bool isUrdu;
  final VoidCallback onToggle;
  const _LangToggle({required this.isUrdu, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: _DuaColors.gold.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _DuaColors.goldLight.withOpacity(0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.translate_rounded, color: _DuaColors.goldLight, size: 14),
            const SizedBox(width: 5),
            Text(
              isUrdu ? 'EN' : 'اردو',
              style: GoogleFonts.lato(color: _DuaColors.goldLight, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 3, height: 16, color: _DuaColors.gold, margin: const EdgeInsets.only(right: 10)),
        Text(
          text.toUpperCase(),
          style: GoogleFonts.lato(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            color: _DuaColors.brown400,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }
}

// Large featured card with gradient
class _FeaturedCard extends StatelessWidget {
  final IconData icon;
  final LinearGradient gradient;
  final String titleEn, titleUr, subtitleEn, subtitleUr, badge;
  final bool isUrdu;
  final VoidCallback onTap;

  const _FeaturedCard({
    required this.icon,
    required this.gradient,
    required this.titleEn,
    required this.titleUr,
    required this.subtitleEn,
    required this.subtitleUr,
    required this.badge,
    required this.isUrdu,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Ink(
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: gradient.colors.first.withOpacity(0.30),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  // Icon container
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                    ),
                    child: Icon(icon, color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 16),
                  // Text
                  Expanded(
                    child: Column(
                      crossAxisAlignment: isUrdu ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        Text(
                          isUrdu ? titleUr : titleEn,
                          textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
                          style: isUrdu
                              ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 17, fontWeight: FontWeight.bold,
                            color: Colors.white, height: 2.0,
                          )
                              : GoogleFonts.playfairDisplay(
                            fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isUrdu ? subtitleUr : subtitleEn,
                          textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
                          style: GoogleFonts.lato(fontSize: 12, color: Colors.white.withOpacity(0.75)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Badge + arrow
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          badge,
                          style: GoogleFonts.lato(
                            fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Icon(
                        isUrdu ? Icons.arrow_back_ios_rounded : Icons.arrow_forward_ios_rounded,
                        color: Colors.white54, size: 14,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Horizontal quick-access pill row
class _QuickAccessRow extends StatelessWidget {
  final List<_QuickItem> items;
  final bool isUrdu;
  const _QuickAccessRow({required this.items, required this.isUrdu});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: items
          .map((item) => Expanded(
        child: Padding(
          padding: EdgeInsets.only(right: item == items.last ? 0 : 10),
          child: _QuickCard(item: item, isUrdu: isUrdu),
        ),
      ))
          .toList(),
    );
  }
}

class _QuickItem {
  final IconData icon;
  final Color color;
  final String labelEn, labelUr;
  final int count;
  final VoidCallback onTap;
  const _QuickItem({
    required this.icon, required this.color,
    required this.labelEn, required this.labelUr,
    required this.count, required this.onTap,
  });
}

class _QuickCard extends StatelessWidget {
  final _QuickItem item;
  final bool isUrdu;
  const _QuickCard({required this.item, required this.isUrdu});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: item.color.withOpacity(0.15)),
            boxShadow: [
              BoxShadow(color: item.color.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 4)),
            ],
          ),
          child: Column(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: item.color.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(item.icon, color: item.color, size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                isUrdu ? item.labelUr : item.labelEn,
                textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
                textAlign: TextAlign.center,
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                  fontSize: 13, fontWeight: FontWeight.bold,
                  color: _DuaColors.brown900, height: 1.8,
                )
                    : GoogleFonts.lato(
                  fontSize: 13, fontWeight: FontWeight.bold,
                  color: _DuaColors.brown900,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(
                  color: item.color.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${item.count}',
                  style: GoogleFonts.lato(
                    fontSize: 11, fontWeight: FontWeight.bold, color: item.color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Slim list card for classic categories
class _ClassicListCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String labelEn, labelUr;
  final int count;
  final bool isUrdu;
  final VoidCallback onTap;

  const _ClassicListCard({
    required this.icon, required this.color,
    required this.labelEn, required this.labelUr,
    required this.count, required this.isUrdu, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withOpacity(0.12)),
              boxShadow: [
                BoxShadow(color: _DuaColors.shadow, blurRadius: 8, offset: const Offset(0, 2)),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    isUrdu ? labelUr : labelEn,
                    textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                      fontSize: 15, fontWeight: FontWeight.bold,
                      color: _DuaColors.brown900, height: 2.0,
                    )
                        : GoogleFonts.playfairDisplay(
                      fontSize: 15, fontWeight: FontWeight.bold,
                      color: _DuaColors.brown900,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$count',
                    style: GoogleFonts.lato(fontSize: 12, fontWeight: FontWeight.bold, color: color),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  isUrdu ? Icons.arrow_back_ios_rounded : Icons.arrow_forward_ios_rounded,
                  size: 13, color: _DuaColors.brown200,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Search result tile
class _SearchResultTile extends StatelessWidget {
  final Dua dua;
  final int index;
  final bool isUrdu;
  const _SearchResultTile({required this.dua, required this.index, required this.isUrdu});

  @override
  Widget build(BuildContext context) {
    final primary = isUrdu ? dua.localizedTitleUrdu() : (dua.arabicTitle ?? dua.title);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DuaDetailScreen(dua: dua))),
          borderRadius: BorderRadius.circular(16),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: _DuaColors.shadow, blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Row(
              textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [_DuaColors.gold, _DuaColors.brown700]),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: isUrdu ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                    children: [
                      Text(
                        primary,
                        textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
                        style: isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 16, fontWeight: FontWeight.bold,
                          color: _DuaColors.brown900, height: 2.0,
                        )
                            : GoogleFonts.amiri(
                          fontSize: 20, fontWeight: FontWeight.w700,
                          color: _DuaColors.brown900, height: 1.4,
                        ),
                      ),
                      if (!isUrdu && dua.title.isNotEmpty)
                        Text(
                          dua.title,
                          style: GoogleFonts.lato(fontSize: 12, color: _DuaColors.brown400),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  isUrdu ? Icons.arrow_back_ios_rounded : Icons.arrow_forward_ios_rounded,
                  size: 14, color: _DuaColors.brown200,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Islamic Geometric Pattern Painter ───────────────────────────
class _IslamicPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.04)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    final cx = size.width / 2;
    final cy = size.height / 2;

    for (var r = 30.0; r < size.width * 1.2; r += 50) {
      canvas.drawCircle(Offset(cx, cy), r, paint);
    }
    for (var i = 0; i < 8; i++) {
      final angle = (i * 3.14159 * 2) / 8;
      canvas.drawLine(
        Offset(cx, cy),
        Offset(cx + size.width * 0.8 * (0.5 * (i % 3 == 0 ? 1.2 : 0.8)), cy + size.height * 0.8),
        paint,
      );
    }
    final starPaint = Paint()
      ..color = _DuaColors.gold.withOpacity(0.06)
      ..style = PaintingStyle.fill;
    _drawStar(canvas, Offset(size.width * 0.85, size.height * 0.2), 38, starPaint);
    _drawStar(canvas, Offset(size.width * 0.1, size.height * 0.7), 24, starPaint);
  }

  void _drawStar(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final angle = (i * 3.14159 * 2) / 8 - 3.14159 / 2;
      final rr = i.isEven ? r : r * 0.45;
      final pt = Offset(center.dx + rr * (1.0 * (angle > 0 ? 1 : -1)).abs(), center.dy + rr * 0.5);
      if (i == 0) path.moveTo(pt.dx, pt.dy); else path.lineTo(pt.dx, pt.dy);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ─────────────────────────────────────────────────────────────────
// DuaListScreen (redesigned)
// ─────────────────────────────────────────────────────────────────
class DuaListScreen extends StatelessWidget {
  final String category;
  final bool isFavoriteView;
  const DuaListScreen({super.key, required this.category, this.isFavoriteView = false});

  @override
  Widget build(BuildContext context) {
    return Consumer2<QuranProvider, SettingsProvider>(
      builder: (context, provider, settings, _) {
        final isUrdu = settings.language == 'ur';
        final titleText = duaCategoryScreenTitle(category, isFavoriteView, isUrdu);
        final List<Dua> displayDuas = isFavoriteView
            ? provider.duas.where((d) => provider.isDuaFavorite(d.slug)).toList()
            : provider.duas.where((d) => d.tags.contains(category)).toList();
        final count = displayDuas.length;

        return Scaffold(
          backgroundColor: _DuaColors.cream,
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                pinned: true,
                backgroundColor: _DuaColors.brown900,
                surfaceTintColor: Colors.transparent,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                  onPressed: () => Navigator.pop(context),
                ),
                title: Text(
                  titleText,
                  textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
                  style: isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                    color: _DuaColors.goldGlow, fontWeight: FontWeight.bold, fontSize: 18, height: 2.0,
                  )
                      : GoogleFonts.playfairDisplay(color: _DuaColors.goldGlow, fontWeight: FontWeight.bold, fontSize: 20),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: _LangToggle(
                      isUrdu: isUrdu,
                      onToggle: () => settings.setLanguage(isUrdu ? 'en' : 'ur'),
                    ),
                  ),
                ],
              ),
              if (count > 0)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                    child: Text(
                      isUrdu ? '$count دعائیں' : '$count duas',
                      style: GoogleFonts.lato(color: _DuaColors.brown400, fontSize: 13),
                    ),
                  ),
                ),
              if (displayDuas.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isFavoriteView ? Icons.favorite_border_rounded : Icons.menu_book_rounded,
                          size: 56, color: _DuaColors.brown200,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isFavoriteView
                              ? (isUrdu ? 'ابھی کوئی پسندیدہ دعا نہیں' : AppLocalizations.of(context).noFavoritesYet)
                              : (isUrdu ? 'اس زمرے میں کوئی دعا نہیں' : AppLocalizations.of(context).noDuasInCategory),
                          style: GoogleFonts.lato(color: _DuaColors.brown400, fontSize: 15),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 80),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                          (context, index) {
                        final dua = displayDuas[index];
                        final isFav = provider.isDuaFavorite(dua.slug);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => Navigator.push(context, MaterialPageRoute(
                                builder: (_) => DuaDetailScreen(dua: dua),
                              )),
                              child: Ink(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: _DuaColors.brown200.withOpacity(0.3)),
                                  boxShadow: [BoxShadow(color: _DuaColors.shadow, blurRadius: 8, offset: const Offset(0, 2))],
                                ),
                                child: Row(
                                  textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(colors: [_DuaColors.gold, _DuaColors.brown700]),
                                      ),
                                      child: Center(
                                        child: Text(
                                          '${index + 1}',
                                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: isUrdu ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            isUrdu ? dua.localizedTitleUrdu() : (dua.arabicTitle ?? dua.title),
                                            textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
                                            style: isUrdu
                                                ? GoogleFonts.notoNastaliqUrdu(
                                              fontSize: 17, fontWeight: FontWeight.bold,
                                              color: _DuaColors.brown900, height: 2.0,
                                            )
                                                : GoogleFonts.amiri(
                                              fontSize: 22, fontWeight: FontWeight.w700,
                                              color: _DuaColors.brown900, height: 1.4,
                                            ),
                                          ),
                                          if (isUrdu && (dua.arabicTitle?.trim().isNotEmpty ?? false))
                                            Text(
                                              dua.arabicTitle!,
                                              textDirection: TextDirection.rtl,
                                              style: GoogleFonts.amiri(
                                                fontSize: 15, color: _DuaColors.brown400, height: 1.5,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: Icon(
                                            isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                            color: isFav ? const Color(0xFFE53935) : _DuaColors.brown200,
                                            size: 20,
                                          ),
                                          onPressed: () => provider.toggleDuaFavorite(dua.slug),
                                        ),
                                        Icon(
                                          isUrdu ? Icons.arrow_back_ios_rounded : Icons.arrow_forward_ios_rounded,
                                          size: 13, color: _DuaColors.brown200,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                      childCount: displayDuas.length,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// DuaDetailScreen (redesigned)
// ─────────────────────────────────────────────────────────────────
class DuaDetailScreen extends StatefulWidget {
  final Dua dua;
  const DuaDetailScreen({super.key, required this.dua});

  @override
  State<DuaDetailScreen> createState() => _DuaDetailScreenState();
}

class _DuaDetailScreenState extends State<DuaDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer2<QuranProvider, SettingsProvider>(
      builder: (context, provider, settings, _) {
        final isUrdu = settings.language == 'ur';
        final fav = provider.isDuaFavorite(widget.dua.slug);
        final barTitle = isUrdu ? widget.dua.localizedTitleUrdu() : widget.dua.title;

        return Scaffold(
          backgroundColor: _DuaColors.cream,
          appBar: AppBar(
            backgroundColor: _DuaColors.brown900,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              barTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
              style: isUrdu
                  ? GoogleFonts.notoNastaliqUrdu(
                color: _DuaColors.goldGlow,
                fontWeight: FontWeight.bold,
                fontSize: 18,
                height: 2.0,
              )
                  : GoogleFonts.playfairDisplay(
                color: _DuaColors.goldGlow,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: fav ? const Color(0xFFEF5350) : Colors.white70,
                ),
                onPressed: () => provider.toggleDuaFavorite(widget.dua.slug),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _LangToggle(
                  isUrdu: isUrdu,
                  onToggle: () => settings.setLanguage(isUrdu ? 'en' : 'ur'),
                ),
              ),
            ],
          ),
          // Font size FAB
          floatingActionButton: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _FabButton(
                heroTag: 'dua_zoom_in',
                icon: Icons.text_increase_rounded,
                onPressed: () => settings.updateFontSize(2.0),
              ),
              const SizedBox(height: 8),
              _FabButton(
                heroTag: 'dua_zoom_out',
                icon: Icons.text_decrease_rounded,
                onPressed: () => settings.updateFontSize(-2.0),
              ),
            ],
          ),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Toggle row
                _buildToggleRow(settings, isUrdu),
                const SizedBox(height: 16),
                // Description
                if (widget.dua.description != null && widget.dua.description!.trim().isNotEmpty)
                  _DescriptionCard(text: widget.dua.description!),
                // Dua lines
                ...List.generate(widget.dua.lines.length, (i) {
                  return Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : 0),
                    child: _DuaLineCard(
                      line: widget.dua.lines[i],
                      lineNumber: i + 1,
                      totalLines: widget.dua.lines.length,
                      settings: settings,
                      isUrdu: isUrdu,
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildToggleRow(SettingsProvider settings, bool isUrdu) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: _DuaColors.shadow, blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ToggleChip(
            icon: Icons.translate_rounded,
            label: isUrdu ? 'ترجمہ' : AppLocalizations.of(context).translation,
            value: settings.showTranslation,
            onChanged: settings.toggleTranslation,
          ),
          Container(width: 1, height: 24, color: _DuaColors.brown200),
          _ToggleChip(
            icon: Icons.abc_rounded,
            label: isUrdu ? 'تلفظ' : AppLocalizations.of(context).transliteration,
            value: settings.showTransliteration,
            onChanged: settings.toggleTransliteration,
          ),
        ],
      ),
    );
  }
}

class _FabButton extends StatelessWidget {
  final String heroTag;
  final IconData icon;
  final VoidCallback onPressed;
  const _FabButton({required this.heroTag, required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.small(
      heroTag: heroTag,
      onPressed: onPressed,
      backgroundColor: _DuaColors.brown900,
      elevation: 4,
      child: Icon(icon, color: _DuaColors.goldLight, size: 20),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final Function(bool) onChanged;
  const _ToggleChip({required this.icon, required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: value ? _DuaColors.gold : _DuaColors.brown200),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.lato(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: value ? _DuaColors.brown900 : _DuaColors.brown400,
          ),
        ),
        const SizedBox(width: 4),
        Switch.adaptive(
          value: value,
          onChanged: onChanged,
          activeColor: _DuaColors.gold,
          activeTrackColor: _DuaColors.gold.withOpacity(0.22),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ],
    );
  }
}

class _DescriptionCard extends StatelessWidget {
  final String text;
  const _DescriptionCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _DuaColors.gold.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _DuaColors.gold.withOpacity(0.15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, size: 16, color: _DuaColors.gold),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.lato(
                color: _DuaColors.brown700,
                fontStyle: FontStyle.italic,
                fontSize: 13,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DuaLineCard extends StatelessWidget {
  final DuaLine line;
  final int lineNumber, totalLines;
  final SettingsProvider settings;
  final bool isUrdu;
  const _DuaLineCard({
    required this.line, required this.lineNumber, required this.totalLines,
    required this.settings, required this.isUrdu,
  });

  @override
  Widget build(BuildContext context) {
    final segTitle = isUrdu ? (line.titleUr ?? line.titleEn ?? '') : (line.titleEn ?? line.titleUr ?? '');

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: _DuaColors.shadow, blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header stripe
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: _DuaColors.brown900,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: _DuaColors.gold.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$lineNumber / $totalLines',
                    style: GoogleFonts.lato(color: _DuaColors.goldLight, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
                if (segTitle.isNotEmpty)
                  Flexible(
                    child: Text(
                      segTitle,
                      textAlign: isUrdu ? TextAlign.right : TextAlign.left,
                      textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 13, color: _DuaColors.goldGlow,
                        fontWeight: FontWeight.bold, height: 2.0,
                      )
                          : GoogleFonts.lato(
                        fontSize: 12, color: _DuaColors.goldGlow,
                        fontWeight: FontWeight.bold, letterSpacing: 0.5,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Arabic text
          if (line.ar != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              child: Text(
                line.ar!,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: 'AmiriQuran',
                  fontSize: settings.arabicFontSize,
                  height: 2.4,
                  color: _DuaColors.brown900,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

          // Transliteration
          if (settings.showTransliteration && (line.transliteration?.isNotEmpty ?? false)) ...[
            Container(
              margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: _DuaColors.gold.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _DuaColors.gold.withOpacity(0.12)),
              ),
              child: Text(
                line.transliteration!,
                textAlign: TextAlign.center,
                style: GoogleFonts.lato(
                  color: _DuaColors.gold,
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                  height: 1.6,
                ),
              ),
            ),
          ],

          // Translation
          if (settings.showTranslation) ...[
            if (isUrdu && (line.ur?.isNotEmpty ?? false))
              _TranslationBlock(
                label: 'اردو ترجمہ',
                text: line.ur!,
                isUrdu: true,
                fontSize: settings.translationFontSize,
              )
            else if (!isUrdu && (line.en?.isNotEmpty ?? false))
              _TranslationBlock(
                label: AppLocalizations.of(context).englishTranslation,
                text: line.en!,
                isUrdu: false,
                fontSize: settings.translationFontSize,
              ),
          ],

          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

class _TranslationBlock extends StatelessWidget {
  final String label, text;
  final bool isUrdu;
  final double fontSize;
  const _TranslationBlock({required this.label, required this.text, required this.isUrdu, required this.fontSize});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _DuaColors.teal.withOpacity(0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _DuaColors.teal.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            alignment: isUrdu ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _DuaColors.teal.withOpacity(0.10),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                label,
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(fontSize: 10, color: _DuaColors.teal, fontWeight: FontWeight.bold, height: 2.0)
                    : GoogleFonts.lato(fontSize: 10, color: _DuaColors.teal, fontWeight: FontWeight.bold, letterSpacing: 0.5),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            text,
            textAlign: isUrdu ? TextAlign.right : TextAlign.left,
            textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
            style: isUrdu
                ? GoogleFonts.notoNastaliqUrdu(fontSize: fontSize + 2, color: _DuaColors.teal, height: 2.2)
                : GoogleFonts.lato(fontSize: fontSize, color: _DuaColors.brown700, height: 1.7),
          ),
        ],
      ),
    );
  }
}