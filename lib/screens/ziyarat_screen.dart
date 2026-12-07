import 'package:quran_app/l10n/app_localizations.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:quran_app/providers/settings_provider.dart';
import 'package:quran_app/rescoures/appcolor.dart';

// ─────────────────────────────────────────────
// Model for a single Ziyarat line
// ─────────────────────────────────────────────
class ZiyaratLine {
  final String arabic;
  final String englishTitle;
  final String urduTitle;
  final String urduTranslation;

  ZiyaratLine({
    required this.arabic,
    required this.englishTitle,
    required this.urduTitle,
    required this.urduTranslation,
  });

  factory ZiyaratLine.fromJson(Map<String, dynamic> json) {
    return ZiyaratLine(
      arabic: json['arabic'] ?? '',
      englishTitle: json['english_title'] ?? '',
      urduTitle: json['urdu_title'] ?? '',
      urduTranslation: json['urdu_translation'] ?? '',
    );
  }
}

// ─────────────────────────────────────────────
// Ziyarat metadata
// ─────────────────────────────────────────────
class _ZiyaratInfo {
  final String assetPath;
  final String nameEn;
  final String nameUr;
  final Color color;

  const _ZiyaratInfo({
    required this.assetPath,
    required this.nameEn,
    required this.nameUr,
    required this.color,
  });
}

const _ziyaratList = [
  _ZiyaratInfo(assetPath: 'assets/ziyarart/hazartmuhammad.json', nameEn: 'Ziyarat - Prophet Muhammad ﷺ', nameUr: 'زیارت - حضرت محمد ﷺ', color: Color(0xFF2E7D32)),
  _ZiyaratInfo(assetPath: 'assets/ziyarart/fatima.json', nameEn: 'Ziyarat - Bibi Fatima (sa)', nameUr: 'زیارت - حضرت فاطمہ زہرا (س)', color: Color(0xFF6A1B9A)),
  _ZiyaratInfo(assetPath: 'assets/ziyarart/ali.json', nameEn: 'Ziyarat - Imam Ali (as)', nameUr: 'زیارت - امام علی (ع)', color: Color(0xFF1565C0)),
  _ZiyaratInfo(assetPath: 'assets/ziyarart/hassan.json', nameEn: 'Ziyarat - Imam Hasan (as)', nameUr: 'زیارت - امام حسن (ع)', color: Color(0xFF00838F)),
  _ZiyaratInfo(assetPath: 'assets/ziyarart/ziyarartashura.json', nameEn: 'Ziyarat-e-Ashura', nameUr: 'زیارت عاشورا', color: Color(0xFFC62828)),
  _ZiyaratInfo(assetPath: 'assets/ziyarart/allshaheedofkarbala.json', nameEn: 'Ziyarat - Shuhada Karbala', nameUr: 'زیارت - شہدائے کربلا', color: Color(0xFF8B0000)),
  _ZiyaratInfo(assetPath: 'assets/ziyarart/hzaynulabdeen.json', nameEn: 'Ziyarat - Imam Zain-ul-Abideen (as)', nameUr: 'زیارت - امام زین العابدین (ع)', color: Color(0xFF4E342E)),
  _ZiyaratInfo(assetPath: 'assets/ziyarart/baqir.json', nameEn: 'Ziyarat - Imam Baqir (as)', nameUr: 'زیارت - امام باقر (ع)', color: Color(0xFF33691E)),
  _ZiyaratInfo(assetPath: 'assets/ziyarart/jaffersadiq.json', nameEn: 'Ziyarat - Imam Jafar Sadiq (as)', nameUr: 'زیارت - امام جعفر صادق (ع)', color: Color(0xFF0D47A1)),
  _ZiyaratInfo(assetPath: 'assets/ziyarart/musakazim.json', nameEn: 'Ziyarat - Imam Musa Kazim (as)', nameUr: 'زیارت - امام موسیٰ کاظم (ع)', color: Color(0xFF4A148C)),
  _ZiyaratInfo(assetPath: 'assets/ziyarart/aliraza.json', nameEn: 'Ziyarat - Imam Ali Raza (as)', nameUr: 'زیارت - امام علی رضا (ع)', color: Color(0xFF006064)),
  _ZiyaratInfo(assetPath: 'assets/ziyarart/muhammadtaqi.json', nameEn: 'Ziyarat - Imam Muhammad Taqi (as)', nameUr: 'زیارت - امام محمد تقی (ع)', color: Color(0xFF827717)),
  _ZiyaratInfo(assetPath: 'assets/ziyarart/alinaqi.json', nameEn: 'Ziyarat - Imam Ali Naqi (as)', nameUr: 'زیارت - امام علی نقی (ع)', color: Color(0xFF37474F)),
  _ZiyaratInfo(assetPath: 'assets/ziyarart/hasanaskari.json', nameEn: 'Ziyarat - Imam Hasan Askari (as)', nameUr: 'زیارت - امام حسن عسکری (ع)', color: Color(0xFF3E2723)),
  _ZiyaratInfo(assetPath: 'assets/ziyarart/mehdi.json', nameEn: 'Ziyarat - Imam Mehdi (atfs)', nameUr: 'زیارت - امام مہدی (عج)', color: Color(0xFF1B5E20)),
  _ZiyaratInfo(assetPath: 'assets/ziyarart/duamarifatimam.json', nameEn: 'Dua Marifat Imam', nameUr: 'دعا معرفت امام', color: Color(0xFF880E4F)),
];

// ─────────────────────────────────────────────
// Ziyarat Grid (list of all ziyarat)
// ─────────────────────────────────────────────
class ZiyaratGridScreen extends StatelessWidget {
  const ZiyaratGridScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        final isUrdu = settings.language == 'ur';
        return Scaffold(
          backgroundColor: Appcolor.bg,
          appBar: AppBar(
            backgroundColor: Appcolor.brown800,
            elevation: 0,
            leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white), onPressed: () => Navigator.pop(context)),
            title: Text(isUrdu ? 'زیارات' : AppLocalizations.of(context).ziyarat, style: GoogleFonts.playfairDisplay(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
            actions: [
              _buildLangToggle(isUrdu, settings),
              const SizedBox(width: 8),
            ],
          ),
          body: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            itemCount: _ziyaratList.length,
            itemBuilder: (context, index) {
              final info = _ziyaratList[index];
              return _buildZiyaratCard(context, info, isUrdu, index);
            },
          ),
        );
      },
    );
  }

  Widget _buildLangToggle(bool isUrdu, SettingsProvider settings) {
    return GestureDetector(
      onTap: () => settings.setLanguage(isUrdu ? 'en' : 'ur'),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white30)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.translate, color: Colors.white, size: 16),
          const SizedBox(width: 4),
          Text(isUrdu ? 'EN' : 'اردو', style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
        ]),
      ),
    );
  }

  Widget _buildZiyaratCard(BuildContext context, _ZiyaratInfo info, bool isUrdu, int index) {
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
            isUrdu ? info.nameUr : info.nameEn,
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
            Navigator.push(context, MaterialPageRoute(builder: (_) => ZiyaratDetailScreen(info: info)));
          },
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Ziyarat Detail Screen — loads JSON and displays
// ─────────────────────────────────────────────
class ZiyaratDetailScreen extends StatefulWidget {
  final _ZiyaratInfo info;
  const ZiyaratDetailScreen({super.key, required this.info});

  @override
  State<ZiyaratDetailScreen> createState() => _ZiyaratDetailScreenState();
}

class _ZiyaratDetailScreenState extends State<ZiyaratDetailScreen> {
  List<ZiyaratLine> _lines = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final raw = await rootBundle.loadString(widget.info.assetPath);
      final List<dynamic> data = jsonDecode(raw) as List<dynamic>;
      setState(() {
        _lines = data.map((e) => ZiyaratLine.fromJson(e as Map<String, dynamic>)).toList();
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading ziyarat: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        final isUrdu = settings.language == 'ur';
        return Scaffold(
          backgroundColor: Appcolor.bg,
          body: CustomScrollView(slivers: [
            _buildSliverAppBar(context, isUrdu, settings),
            if (_isLoading)
              const SliverFillRemaining(child: Center(child: CircularProgressIndicator(color: Appcolor.goldAccent)))
            else if (_lines.isEmpty)
              SliverFillRemaining(child: Center(child: Text(isUrdu ? 'کوئی ڈیٹا نہیں' : AppLocalizations.of(context).noData, style: GoogleFonts.lato(color: Appcolor.brown400))))
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildLineCard(index, _lines[index], isUrdu),
                    childCount: _lines.length,
                  ),
                ),
              ),
          ]),
        );
      },
    );
  }

  SliverAppBar _buildSliverAppBar(BuildContext context, bool isUrdu, SettingsProvider settings) {
    final c = widget.info.color;
    return SliverAppBar(
      expandedHeight: 200, pinned: true, stretch: true, backgroundColor: c,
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
        centerTitle: true, titlePadding: EdgeInsets.zero,
        title: LayoutBuilder(builder: (ctx, constraints) {
          final isCollapsed = constraints.maxHeight <= kToolbarHeight + MediaQuery.of(ctx).padding.top;
          if (!isCollapsed) return const SizedBox.shrink();
          return Padding(padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Text(isUrdu ? widget.info.nameUr : widget.info.nameEn, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)));
        }),
        background: Stack(fit: StackFit.expand, children: [
          Container(decoration: BoxDecoration(gradient: LinearGradient(colors: [c, c.withOpacity(0.65)], begin: Alignment.topLeft, end: Alignment.bottomRight))),
          Center(child: Opacity(opacity: 0.08, child: Icon(Icons.place, size: 160, color: Colors.white))),
          Positioned(bottom: 40, left: 20, right: 20, child: Column(children: [
            const Icon(Icons.place_outlined, color: Colors.white60, size: 32),
            const SizedBox(height: 8),
            Text(widget.info.nameUr, textDirection: TextDirection.rtl, textAlign: TextAlign.center,
              style: GoogleFonts.notoNastaliqUrdu(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold, height: 2.0)),
            Text(widget.info.nameEn, textAlign: TextAlign.center,
              style: GoogleFonts.playfairDisplay(fontSize: 14, color: Colors.white70, fontWeight: FontWeight.bold)),
            if (!_isLoading)
              Text('${_lines.length} lines', style: GoogleFonts.lato(color: Colors.white54, fontSize: 11)),
          ])),
          Positioned(bottom: -1, left: 0, right: 0, height: 36, child: Container(decoration: const BoxDecoration(color: Appcolor.bg, borderRadius: BorderRadius.vertical(top: Radius.circular(36))))),
        ]),
      ),
    );
  }

  Widget _buildLineCard(int index, ZiyaratLine line, bool isUrdu) {
    final c = widget.info.color;
    return Container(
      margin: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.withOpacity(0.08)),
        boxShadow: [BoxShadow(color: c.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // Number + English title header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(color: c.withOpacity(0.06), borderRadius: const BorderRadius.vertical(top: Radius.circular(18))),
          child: Row(children: [
            Container(width: 28, height: 28, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(7)),
              child: Center(child: Text('${index + 1}', style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)))),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (isUrdu)
                Text(line.urduTitle, textDirection: TextDirection.rtl, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.notoNastaliqUrdu(fontSize: 11, fontWeight: FontWeight.bold, color: c, height: 1.8))
              else
                Text(line.englishTitle, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.lato(fontSize: 10, color: Appcolor.brown400)),
            ])),
          ]),
        ),
        // Arabic
        if (line.arabic.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Text(line.arabic, textAlign: TextAlign.center, textDirection: TextDirection.rtl,
              style: const TextStyle(fontFamily: 'AmiriQuran', fontSize: 20, height: 2.2, color: Appcolor.brown800, fontWeight: FontWeight.bold)),
          ),
        // Urdu translation
        if (isUrdu && line.urduTranslation.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Appcolor.green700.withOpacity(0.04), borderRadius: BorderRadius.circular(12), border: Border.all(color: Appcolor.green700.withOpacity(0.1))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: Appcolor.green700.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                      child: Text('اردو ترجمہ', style: GoogleFonts.notoNastaliqUrdu(fontSize: 9, color: Appcolor.green700, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(line.urduTranslation, textAlign: TextAlign.right, textDirection: TextDirection.rtl,
                  style: GoogleFonts.notoNastaliqUrdu(fontSize: 14, color: Appcolor.green700, height: 2.1)),
              ]),
            ),
          ),
        const SizedBox(height: 8),
      ]),
    );
  }
}
