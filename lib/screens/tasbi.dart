import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quran_app/rescoures/appcolor.dart';
import 'package:provider/provider.dart';
import 'package:quran_app/ad_manager/controller_ads.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:quran_app/l10n/app_localizations.dart';
import 'package:quran_app/models/dhikr_preset.dart';

// ─── Color Palette ────────────────────────────────────────────────────────────
const _brown800   = Color(0xFF4E342E);
const _brown600   = Color(0xFF6D4C41);
const _brown400   = Color(0xFF8D6E63);
const _brown200   = Color(0xFFBCAAA4);
const _goldAccent = Color(0xFFC8973A);

class TasbiScreen extends StatefulWidget {
  const TasbiScreen({super.key});
  @override
  State<TasbiScreen> createState() => _TasbiScreenState();
}

class _TasbiScreenState extends State<TasbiScreen> with TickerProviderStateMixin {
  int _selectedTab = 0;

  // ── Tasbeeh Fatima ────────────────────────────────────────────
  final List<int>    _targets     = [34, 33, 33];
  final List<String> _arabic      = ['اللَّهُ أَكْبَرُ', 'الْحَمْدُ لِلَّهِ', 'سُبْحَانَ اللَّهِ'];
  final List<String> _translit    = ['Allahu Akbar', 'Alhamdulillah', 'SubhanAllah'];
  List<String> _translation(AppLocalizations l) => [l.meaningAllahuAkbar, l.meaningAlhamdulillah, l.meaningSubhanAllah];
  List<int> _counts               = [0, 0, 0];
  int  _step                      = 0;
  bool _complete                  = false;
  bool _stepJustDone              = false;

  // ── Dhikr (v1.1.0: presets, targets, custom dhikr, saved progress) ──
  int _unlimitedCount = 0;
  String _dhikrId = DhikrPreset.free.id;
  int? _targetOverride;
  Map<String, int> _dhikrCounts = {};
  List<DhikrPreset> _custom = [];

  static const _kFatima = 'tasbih_fatima_progress';
  static const _kDhikrId = 'tasbih_dhikr_id';
  static const _kTarget = 'tasbih_dhikr_target';
  static const _kCounts = 'tasbih_dhikr_counts';
  static const _kCustom = 'tasbih_custom_dhikr';

  List<DhikrPreset> get _allDhikr => [...DhikrPreset.builtIn, ..._custom];
  DhikrPreset get _dhikr =>
      _allDhikr.firstWhere((d) => d.id == _dhikrId, orElse: () => DhikrPreset.free);
  int get _dhikrTarget => _targetOverride ?? _dhikr.defaultTarget;

  Future<void> _loadProgress() async {
    final p = await SharedPreferences.getInstance();
    try {
      final f = p.getString(_kFatima);
      if (f != null) {
        final j = json.decode(f) as Map<String, dynamic>;
        _counts = (j['c'] as List).map((e) => e as int).toList();
        _step = j['s'] as int;
        _complete = j['done'] as bool? ?? false;
      }
      final c = p.getString(_kCustom);
      if (c != null) {
        _custom = (json.decode(c) as List).map((e) => DhikrPreset.fromJson(e as Map<String, dynamic>)).toList();
      }
      final counts = p.getString(_kCounts);
      if (counts != null) {
        _dhikrCounts = (json.decode(counts) as Map<String, dynamic>).map((k, v) => MapEntry(k, v as int));
      }
    } catch (_) {}
    _dhikrId = p.getString(_kDhikrId) ?? DhikrPreset.free.id;
    _targetOverride = p.getInt(_kTarget);
    _unlimitedCount = _dhikrCounts[_dhikrId] ?? 0;
    if (mounted) setState(() {});
  }

  Future<void> _saveProgress() async {
    final p = await SharedPreferences.getInstance();
    _dhikrCounts[_dhikrId] = _unlimitedCount;
    await p.setString(_kFatima, json.encode({'c': _counts, 's': _step, 'done': _complete}));
    await p.setString(_kCounts, json.encode(_dhikrCounts));
    await p.setString(_kDhikrId, _dhikrId);
    final t = _targetOverride;
    t == null ? await p.remove(_kTarget) : await p.setInt(_kTarget, t);
    await p.setString(_kCustom, json.encode(_custom.map((e) => e.toJson()).toList()));
  }

  void _selectDhikr(DhikrPreset d) {
    setState(() {
      _dhikrCounts[_dhikrId] = _unlimitedCount;
      _dhikrId = d.id;
      _targetOverride = null;
      _unlimitedCount = _dhikrCounts[d.id] ?? 0;
    });
    _saveProgress();
  }

  // ── Animations ────────────────────────────────────────────────
  AnimationController? _bounceCtrl;
  AnimationController? _completeCtrl;
  Animation<double>?   _bounceAnim;
  Animation<double>?   _completeAnim;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _bounceCtrl   = AnimationController(vsync: this, duration: const Duration(milliseconds: 110));
    _completeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _bounceAnim   = Tween<double>(begin: 1.0, end: 0.90)
        .animate(CurvedAnimation(parent: _bounceCtrl!, curve: Curves.easeInOut));
    _completeAnim = CurvedAnimation(parent: _completeCtrl!, curve: Curves.elasticOut);
    _initialized  = true;
    _loadProgress();
  }

  @override
  void dispose() {
    _bounceCtrl?.dispose();
    _completeCtrl?.dispose();
    super.dispose();
  }

  void _bounce() {
    if (!_initialized) return;
    _bounceCtrl?.forward().then((_) => _bounceCtrl?.reverse());
  }

  void _onFatimaTap() {
    if (_complete) return;
    HapticFeedback.lightImpact();
    _bounce();
    setState(() {
      final si = _step;
      if (_counts[si] < _targets[si]) {
        _counts[si]++;
        if (_counts[si] == _targets[si]) {
          HapticFeedback.heavyImpact();
          if (si == 2) {
            _complete = true;
            _completeCtrl?.forward(from: 0);
          } else {
            _stepJustDone = true;
            Future.delayed(const Duration(milliseconds: 600), () {
              if (mounted) setState(() { _step++; _stepJustDone = false; });
              _saveProgress();
            });
          }
        }
      }
    });
    _saveProgress();
  }

  void _resetFatima() {
    HapticFeedback.mediumImpact();
    setState(() {
      _counts       = [0, 0, 0];
      _step         = 0;
      _complete     = false;
      _stepJustDone = false;
      _completeCtrl?.reset();
    });
    _saveProgress();
  }

  void _onUnlimitedTap() {
    HapticFeedback.lightImpact();
    _bounce();
    final t = _dhikrTarget;
    if (t > 0 && _unlimitedCount >= t) return;
    setState(() => _unlimitedCount++);
    if (t > 0 && _unlimitedCount == t) HapticFeedback.heavyImpact();
    _saveProgress();
  }

  void _resetUnlimited() {
    HapticFeedback.mediumImpact();
    setState(() => _unlimitedCount = 0);
    _saveProgress();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Appcolor.bg,
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(image: AssetImage("assets/images/mosque.png"),
          alignment: Alignment.bottomCenter),

        ),
        child: Column(
          children: [
            _buildHeader(),
            _buildTabBar(),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: _selectedTab == 0
                    ? _fatimaBody(key: const ValueKey('f'))
                    : _unlimitedBody(key: const ValueKey('u')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      color: Appcolor.appbarbg,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              IconButton(
                icon: Icon(Icons.arrow_back_ios_new, color: _brown800, size: 18),
                onPressed: () {
                  Provider.of<InterAdController>(context, listen: false).onTapped();
                  Navigator.pop(context);
                },
                padding: EdgeInsets.symmetric(horizontal: 12),
              ),
              Expanded(
                child: Text(
                  'تسبيح  ·  ${AppLocalizations.of(context).tasbihTitle}',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.amiri(
                      color: _brown800, fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                icon: Icon(Icons.refresh_rounded, color: _brown600, size: 20),
                onPressed: _selectedTab == 0 ? _resetFatima : _resetUnlimited,
                padding: EdgeInsets.symmetric(horizontal: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Tab Bar ───────────────────────────────────────────────────
  Widget _buildTabBar() {
    return Container(
      color: Appcolor.appbarbg,
      padding: EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: Appcolor.bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _brown200.withOpacity(0.5)),
        ),
        padding: EdgeInsets.all(4),
        child: Row(
          children: [
            _tab(0, 'تسبيح الزهراء', '34+33+33'),
            _tab(1, 'ذِكْر', AppLocalizations.of(context).unlimited),
          ],
        ),
      ),
    );
  }

  Widget _tab(int i, String arabic, String sub) {
    final sel = _selectedTab == i;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: sel ? Appcolor.appbarbg : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: sel ? Border.all(color: _goldAccent.withOpacity(0.5)) : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(arabic,
                  style: GoogleFonts.amiri(
                    color: sel ? _brown800 : _brown400,
                    fontSize: 14,
                    fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                  )),
              SizedBox(width: 4),
              Text('  $sub',
                  style: GoogleFonts.lato(
                    color: sel ? _goldAccent : _brown200,
                    fontSize: 10,
                  )),
            ],
          ),
        ),
      ),
    );
  }

  // ── Fatima Body ───────────────────────────────────────────────
  Widget _fatimaBody({Key? key}) {
    final count  = _counts[_step];
    final target = _targets[_step];

    return Column(
      key: key,
      children: [
        // ── Step Indicator ───────────────────────────────────
        Padding(
          padding: EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Row(
            children: List.generate(3, (i) {
              final done   = _counts[i] >= _targets[i];
              final active = i == _step && !_complete;
              return Expanded(
                child: Row(
                  children: [
                    if (i > 0)
                      Expanded(
                        child: Container(
                          height: 1.5,
                          color: _counts[i - 1] >= _targets[i - 1]
                              ? _goldAccent
                              : _brown200,
                        ),
                      ),
                    Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: active ? 32 : 24,
                          height: active ? 32 : 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: done
                                ? _goldAccent
                                : active ? Appcolor.appbarbg : Appcolor.bg,
                            border: Border.all(
                              color: (active || done) ? _goldAccent : _brown200,
                              width: 1.5,
                            ),
                          ),
                          child: Center(
                            child: done
                                ? Icon(Icons.check, size: 13, color: Colors.white)
                                : Text('${i + 1}',
                                style: GoogleFonts.lato(
                                  color: active ? _brown800 : _brown400,
                                  fontSize: active ? 12 : 10,
                                  fontWeight: FontWeight.bold,
                                )),
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(_translit[i],
                            style: GoogleFonts.lato(
                              color: (active || done) ? _brown800 : _brown400,
                              fontSize: 9,
                              fontWeight: (active || done) ? FontWeight.bold : FontWeight.normal,
                            )),
                        Text('×${_targets[i]}',
                            style: GoogleFonts.lato(
                              color: (active || done) ? _goldAccent : _brown200,
                              fontSize: 9,
                            )),
                      ],
                    ),
                    if (i < 2)
                      Expanded(
                        child: Container(
                          height: 1.5,
                          color: done ? _goldAccent : _brown200,
                        ),
                      ),
                  ],
                ),
              );
            }),
          ),
        ),

        // ── Arabic Text ──────────────────────────────────────
        SizedBox(height: 10),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          child: Padding(
            key: ValueKey(_step),
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: _goldAccent.withOpacity(0.06),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _goldAccent.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  Text(
                    _arabic[_step],
                    textAlign: TextAlign.center,
                    style: GoogleFonts.amiri(
                      color: _brown800, fontSize: 32, height: 1.8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(_translit[_step],
                      style: GoogleFonts.lato(
                          color: _goldAccent, fontSize: 13, fontWeight: FontWeight.w600)),
                  Text(_translation(AppLocalizations.of(context))[_step],
                      style: GoogleFonts.lato(color: _brown400, fontSize: 12)),
                ],
              ),
            ),
          ),
        ),

        // ── Counter ──────────────────────────────────────────
        const Spacer(),
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 180, height: 180,
              child: CircularProgressIndicator(
                value: target > 0 ? count / target : 0,
                strokeWidth: 4,
                backgroundColor: _brown200.withOpacity(0.35),
                valueColor: const AlwaysStoppedAnimation<Color>(_goldAccent),
                strokeCap: StrokeCap.round,
              ),
            ),
            AnimatedBuilder(
              animation: _bounceAnim ?? const AlwaysStoppedAnimation(1.0),
              builder: (_, child) => Transform.scale(scale: _bounceAnim?.value ?? 1.0, child: child),
              child: GestureDetector(
                onTap: _complete ? null : _onFatimaTap,
                child: Container(
                  width: 150, height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Appcolor.appbarbg,
                    border: Border.all(color: _goldAccent.withOpacity(0.45), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                          color: _brown400.withOpacity(0.2),
                          blurRadius: 14, offset: Offset(0, 4)),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 120),
                        transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                        child: Text('$count',
                            key: ValueKey(count),
                            style: GoogleFonts.lato(
                              color: _brown800, fontSize: 50,
                              fontWeight: FontWeight.w300, height: 1,
                            )),
                      ),
                      Text(AppLocalizations.of(context).ofTarget('$target'),
                          style: GoogleFonts.lato(color: _brown400, fontSize: 14)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),

        // ── Status ───────────────────────────────────────────
        const SizedBox(height: 10),
        SizedBox(
          height: 34,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            child: _statusWidget(),
          ),
        ),
        const Spacer(),
      ],
    );
  }

  Widget _statusWidget() {
    if (_complete) {
      return ScaleTransition(
        key: const ValueKey('done'),
        scale: _completeAnim ?? const AlwaysStoppedAnimation(1.0),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 7),
          decoration: BoxDecoration(
            color: _goldAccent.withOpacity(0.10),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _goldAccent.withOpacity(0.5)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle_rounded, color: _goldAccent, size: 16),
              SizedBox(width: 6),
              Text('${AppLocalizations.of(context).completed}  اللّٰه أكبر',
                  style: GoogleFonts.lato(
                      color: _brown800, fontWeight: FontWeight.w700, fontSize: 13)),
            ],
          ),
        ),
      );
    }
    if (_stepJustDone && _step < 2) {
      return Container(
        key: const ValueKey('nxt'),
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: Appcolor.appbarbg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _goldAccent.withOpacity(0.35)),
        ),
        child: Text(AppLocalizations.of(context).nextDhikr(_targets[_step + 1], _translit[_step + 1]),
            style: GoogleFonts.lato(
                color: _brown800, fontSize: 12, fontWeight: FontWeight.w600)),
      );
    }
    final rem = _targets[_step] - _counts[_step];
    return Text(
      key: const ValueKey('rem'),
      _counts[_step] == 0 ? AppLocalizations.of(context).tapToBegin : AppLocalizations.of(context).remainingCount(rem),
      style: GoogleFonts.lato(color: _brown400, fontSize: 12),
    );
  }

  // ── Unlimited Body ────────────────────────────────────────────
  Widget _unlimitedBody({Key? key}) {
    return Column(
      key: key,
      children: [
        // Label (v1.1.0: tap to choose dhikr)
        SizedBox(height: 20),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: GestureDetector(
            onTap: _showDhikrPicker,
            child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: _goldAccent.withOpacity(0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _goldAccent.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: Appcolor.appbarbg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.all_inclusive, color: _goldAccent, size: 17),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_dhikr.arabic.isEmpty ? _dhikr.transliteration : _dhikr.arabic,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.amiri(
                              color: _brown800, fontSize: 20, fontWeight: FontWeight.bold)),
                      Text(
                          _dhikr.id == DhikrPreset.free.id && _dhikrTarget == 0
                              ? AppLocalizations.of(context).dhikrNoLimit
                              : '${_dhikr.transliteration} · ${_dhikrTarget == 0 ? AppLocalizations.of(context).noLimit : '×$_dhikrTarget'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.lato(color: _brown400, fontSize: 11)),
                    ],
                  ),
                ),
                Icon(Icons.expand_more_rounded, color: _brown600, size: 20),
              ],
            ),
          ),
          ),
        ),
        SizedBox(height: 10),
        _targetRow(),

        const Spacer(),

        // Big tap circle
        AnimatedBuilder(
          animation: _bounceAnim ?? const AlwaysStoppedAnimation(1.0),
          builder: (_, child) => Transform.scale(scale: _bounceAnim?.value ?? 1.0, child: child),
          child: GestureDetector(
            onTap: _onUnlimitedTap,
            child: Container(
              width: 180, height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Appcolor.appbarbg,
                border: Border.all(color: _goldAccent.withOpacity(0.45), width: 1.5),
                boxShadow: [
                  BoxShadow(
                      color: _goldAccent.withOpacity(0.10),
                      blurRadius: 24, spreadRadius: 4),
                  BoxShadow(
                      color: _brown400.withOpacity(0.18),
                      blurRadius: 14, offset: Offset(0, 4)),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 120),
                    transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                    child: Text('$_unlimitedCount',
                        key: ValueKey(_unlimitedCount),
                        style: GoogleFonts.lato(
                          color: _brown800, fontSize: 52,
                          fontWeight: FontWeight.w300, height: 1,
                        )),
                  ),
                  SizedBox(height: 4),
                  Text(_dhikrTarget == 0 ? '∞' : AppLocalizations.of(context).ofTarget('$_dhikrTarget'),
                      style: GoogleFonts.lato(color: _goldAccent, fontSize: _dhikrTarget == 0 ? 18 : 13)),
                ],
              ),
            ),
          ),
        ),

        SizedBox(height: 10),
        Text(_dhikrTarget > 0 && _unlimitedCount >= _dhikrTarget ? AppLocalizations.of(context).targetReached : AppLocalizations.of(context).tapToCount,
            style: GoogleFonts.lato(color: _brown400, fontSize: 12)),

        const Spacer(),
      ],
    );
  }

  // ── Target chips (33 / 34 / 100 / 1000 / ∞) ─────────────────────
  Widget _targetRow() {
    final l = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (final t in DhikrPreset.targets)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                label: Text(t == 0 ? '∞' : '$t'),
                selected: _dhikrTarget == t,
                selectedColor: _goldAccent.withOpacity(0.25),
                backgroundColor: Appcolor.bg,
                side: BorderSide(color: _goldAccent.withOpacity(0.3)),
                labelStyle: GoogleFonts.lato(color: _brown800, fontWeight: FontWeight.w600, fontSize: 12),
                tooltip: t == 0 ? l.noLimit : l.target,
                onSelected: (_) {
                  setState(() => _targetOverride = t == _dhikr.defaultTarget ? null : t);
                  _saveProgress();
                },
              ),
            ),
        ],
      ),
    );
  }

  void _showDhikrPicker() {
    final l = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Appcolor.bg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          maxChildSize: 0.95,
          builder: (ctx, ctrl) => ListView(
            controller: ctrl,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              Text(l.chooseDhikr,
                  style: GoogleFonts.amiri(color: _brown800, fontSize: 20, fontWeight: FontWeight.bold)),
              for (final d in _allDhikr)
                ListTile(
                  selected: d.id == _dhikrId,
                  selectedColor: _brown800,
                  title: Text(d.arabic.isEmpty ? d.transliteration : d.arabic,
                      style: GoogleFonts.amiri(color: _brown800, fontSize: 18)),
                  subtitle: Text(
                    [d.transliteration, d.meaning(l), if (d.defaultTarget > 0) '×${d.defaultTarget}']
                        .where((e) => e.isNotEmpty)
                        .join(' · '),
                    style: GoogleFonts.lato(color: _brown400, fontSize: 12),
                  ),
                  trailing: d.custom
                      ? IconButton(
                          tooltip: l.delete,
                          icon: Icon(Icons.delete_outline, color: _brown600),
                          onPressed: () {
                            setState(() {
                              _custom.removeWhere((c) => c.id == d.id);
                              _dhikrCounts.remove(d.id);
                              if (_dhikrId == d.id) {
                                _dhikrId = DhikrPreset.free.id;
                                _targetOverride = null;
                                _unlimitedCount = _dhikrCounts[_dhikrId] ?? 0;
                              }
                            });
                            setSheet(() {});
                            _saveProgress();
                          },
                        )
                      : null,
                  onTap: () {
                    Navigator.pop(ctx);
                    _selectDhikr(d);
                  },
                ),
              const Divider(),
              ListTile(
                leading: Icon(Icons.add_circle_outline, color: _goldAccent),
                title: Text(l.addCustomDhikr, style: GoogleFonts.lato(color: _brown800, fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(ctx);
                  _addCustomDhikr();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addCustomDhikr() async {
    final l = AppLocalizations.of(context);
    final textCtrl = TextEditingController();
    final targetCtrl = TextEditingController(text: '100');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Appcolor.bg,
        title: Text(l.customDhikr, style: GoogleFonts.lato(color: _brown800, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: textCtrl, decoration: InputDecoration(labelText: l.dhikrText)),
            TextField(
              controller: targetCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l.target, helperText: '0 = ${l.noLimit}'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.save)),
        ],
      ),
    );
    final text = textCtrl.text.trim();
    if (ok != true || text.isEmpty) return;
    final target = (int.tryParse(targetCtrl.text.trim()) ?? 0).clamp(0, 100000);
    final isArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(text);
    final d = DhikrPreset(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      arabic: isArabic ? text : '',
      transliteration: isArabic ? '' : text,
      defaultTarget: target,
      custom: true,
    );
    setState(() => _custom.add(d));
    _selectDhikr(d);
  }
}
