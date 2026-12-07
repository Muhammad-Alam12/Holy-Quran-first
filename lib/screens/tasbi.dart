import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quran_app/rescoures/appcolor.dart';
import 'package:provider/provider.dart';
import 'package:quran_app/ad_manager/controller_ads.dart';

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
  final List<String> _translation = ['Allah is the Greatest', 'All praise be to Allah', 'Glory be to Allah'];
  List<int> _counts               = [0, 0, 0];
  int  _step                      = 0;
  bool _complete                  = false;
  bool _stepJustDone              = false;

  // ── Unlimited ─────────────────────────────────────────────────
  int _unlimitedCount = 0;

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
            });
          }
        }
      }
    });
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
  }

  void _onUnlimitedTap() {
    HapticFeedback.lightImpact();
    _bounce();
    setState(() => _unlimitedCount++);
  }

  void _resetUnlimited() {
    HapticFeedback.mediumImpact();
    setState(() => _unlimitedCount = 0);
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
                  'تسبيح  ·  Tasbi',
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
            _tab(1, 'ذِكْر', 'Unlimited'),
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
                  Text(_translation[_step],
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
                      Text('of $target',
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
              Text('Completed!  اللّٰه أكبر',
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
        child: Text('Next: ${_translit[_step + 1]}  ×${_targets[_step + 1]}',
            style: GoogleFonts.lato(
                color: _brown800, fontSize: 12, fontWeight: FontWeight.w600)),
      );
    }
    final rem = _targets[_step] - _counts[_step];
    return Text(
      key: const ValueKey('rem'),
      _counts[_step] == 0 ? 'Tap to begin' : '$rem remaining',
      style: GoogleFonts.lato(color: _brown400, fontSize: 12),
    );
  }

  // ── Unlimited Body ────────────────────────────────────────────
  Widget _unlimitedBody({Key? key}) {
    return Column(
      key: key,
      children: [
        // Label
        SizedBox(height: 20),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ذِكْرُ اللَّهِ',
                        style: GoogleFonts.amiri(
                            color: _brown800, fontSize: 20, fontWeight: FontWeight.bold)),
                    Text('Dhikrullah · No limit',
                        style: GoogleFonts.lato(color: _brown400, fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
        ),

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
                  Text('∞', style: GoogleFonts.lato(color: _goldAccent, fontSize: 18)),
                ],
              ),
            ),
          ),
        ),

        SizedBox(height: 10),
        Text('Tap to count',
            style: GoogleFonts.lato(color: _brown400, fontSize: 12)),

        const Spacer(),
      ],
    );
  }
}