import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../data/dass_items.dart';
import '../models/model_loader.dart';
import '../models/respondent_identity.dart';
import '../utils/data_logger.dart';
import '../widgets/choice_row.dart';
import 'result_page.dart';

class InputPage extends StatefulWidget {
  final RespondentIdentity respondent;

  const InputPage({
    super.key,
    required this.respondent,
  });

  @override
  State<InputPage> createState() => _InputPageState();
}

class _InputPageState extends State<InputPage> with TickerProviderStateMixin {
  int step = 0; // 0=Ekonomi, 1=DASS

  int? econ; // 1..5
  final List<int?> dass = List<int?>.filled(21, null);

  final econLabels = const [
    "Normal",
    "Ringan",
    "Sedang",
    "Berat",
    "Sangat Berat",
  ];

  bool get econValid => econ != null;
  bool get dassValid => !dass.contains(null);
  int get answeredDass => dass.where((x) => x != null).length;

  final ScrollController _scrollCtrl = ScrollController();

  final GlobalKey _econCardKey = GlobalKey();
  late final List<GlobalKey> _dassCardKeys =
      List<GlobalKey>.generate(dassItems.length, (_) => GlobalKey());

  late final AnimationController _bgCtrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  )..repeat(reverse: true);

  late final AnimationController _stepCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  late final AnimationController _shakeCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  late final Animation<double> _shakeX = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0, end: -10), weight: 1),
    TweenSequenceItem(tween: Tween(begin: -10, end: 10), weight: 1),
    TweenSequenceItem(tween: Tween(begin: 10, end: -8), weight: 1),
    TweenSequenceItem(tween: Tween(begin: -8, end: 8), weight: 1),
    TweenSequenceItem(tween: Tween(begin: 8, end: -5), weight: 1),
    TweenSequenceItem(tween: Tween(begin: -5, end: 5), weight: 1),
    TweenSequenceItem(tween: Tween(begin: 5, end: 0), weight: 1),
  ]).animate(
    CurvedAnimation(parent: _shakeCtrl, curve: Curves.easeOutCubic),
  );

  bool _shakeEconomy = false;
  int? _shakeDassIndex;

  @override
  void dispose() {
    _bgCtrl.dispose();
    _stepCtrl.dispose();
    _shakeCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    try {
      final answers = dass.map((e) => e!).toList();

      await DataLogger.append(
        fullName: widget.respondent.trimmedFullName,
        economicX: econ!,
        dassAnswers: answers,
      );

      final pack = await ModelPack.load();
      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResultPage(
            pack: pack,
            economicX: econ!.toDouble(),
            dassAnswers: answers,
            userName: widget.respondent.trimmedFullName,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal proses: $e")));
    }
  }

  void _goNext() {
    if (step == 0) {
      if (!econValid) {
        setState(() {});
        _notifyInvalidEconomy();
        return;
      }
      _animateStepChange(to: 1);
    } else {
      if (!dassValid) {
        setState(() {});
        _notifyInvalidDass();
        return;
      }
      _submit();
    }
  }

  void _goBack() {
    if (step == 0) {
      Navigator.pop(context);
    } else {
      _animateStepChange(to: 0);
    }
  }

  void _animateStepChange({required int to}) async {
    await _stepCtrl.forward();
    if (!mounted) return;

    setState(() => step = to);
    _stepCtrl.reset();

    await Future<void>.delayed(const Duration(milliseconds: 40));
    if (!mounted) return;

    _scrollCtrl.animateTo(
      0,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _notifyInvalidEconomy() async {
    HapticFeedback.mediumImpact();

    setState(() {
      _shakeEconomy = true;
      _shakeDassIndex = null;
    });

    final ctx = _econCardKey.currentContext;
    if (ctx != null) {
      await Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
        alignment: 0.12,
      );
    }

    _shakeCtrl.forward(from: 0);
  }

  Future<void> _notifyInvalidDass() async {
    HapticFeedback.mediumImpact();

    final firstMissing = dass.indexWhere((x) => x == null);
    if (firstMissing < 0) return;

    setState(() {
      _shakeEconomy = false;
      _shakeDassIndex = firstMissing;
    });

    final ctx = _dassCardKeys[firstMissing].currentContext;
    if (ctx != null) {
      await Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        alignment: 0.12,
      );
    }

    _shakeCtrl.forward(from: 0);
  }

  Widget _glassyCard({required Widget child, Key? key}) {
    return ClipRRect(
      key: key,
      borderRadius: BorderRadius.circular(26),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: Colors.white.withOpacity(0.55)),
            gradient: LinearGradient(
              colors: [
                Colors.white.withOpacity(0.78),
                Colors.white.withOpacity(0.62),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A000000),
                blurRadius: 28,
                offset: Offset(0, 16),
              ),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    );
  }

  Widget _shakeWrap({
    required Widget child,
    required bool enabled,
  }) {
    if (!enabled) return child;

    return AnimatedBuilder(
      animation: _shakeCtrl,
      builder: (_, __) {
        return Transform.translate(
          offset: Offset(_shakeX.value, 0),
          child: child,
        );
      },
    );
  }

  Widget _tinyHint(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        height: 1.45,
        color: Color(0xFF5B5B5B),
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _bigQuestion(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 19.5,
        height: 1.25,
        fontWeight: FontWeight.w900,
        letterSpacing: -0.4,
      ),
    );
  }

  Widget _sectionChip(String text, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: Colors.white.withOpacity(0.55),
        border: Border.all(color: Colors.white.withOpacity(0.7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14.5, color: Colors.black54),
            const SizedBox(width: 6),
          ],
          Text(
            text,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final progress = step == 0 ? 0.48 : 0.92;

    final title = step == 0 ? "Tekanan Ekonomi" : "DASS-21";
    final sub = step == 0 ? "Step 1/2" : "Step 2/2 • 1 minggu terakhir";

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      child: _glassyCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: LinearGradient(
                      colors: [
                        cs.primary.withOpacity(0.20),
                        cs.primary.withOpacity(0.06),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    border: Border.all(color: cs.primary.withOpacity(0.15)),
                  ),
                  child: Icon(
                    step == 0
                        ? Icons.trending_up_rounded
                        : Icons.fact_check_rounded,
                    color: cs.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Skrining DASS-21",
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w900,
                          color: cs.primary.withOpacity(0.95),
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        sub,
                        style: const TextStyle(
                          color: Colors.black54,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.60),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: cs.primary.withOpacity(0.12),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.person_rounded,
                              size: 18,
                              color: cs.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                widget.respondent.trimmedFullName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedBuilder(
                  animation: _bgCtrl,
                  builder: (_, __) {
                    final t = _bgCtrl.value;
                    return Transform.translate(
                      offset: Offset(0, -2 + (t * 4)),
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        color: cs.primary.withOpacity(0.35),
                        size: 22,
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 9,
                backgroundColor: Colors.black12,
                valueColor: AlwaysStoppedAnimation(cs.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepEconomy() {
    final econCard = _glassyCard(
      key: _econCardKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _bigQuestion(
            "Seberapa besar tekanan ekonomi yang kamu rasakan saat ini?",
          ),
          const SizedBox(height: 10),
          _tinyHint(
            "Pilih yang paling menggambarkan kondisi kamu belakangan ini. Contoh: biaya kos/kontrakan, uang makan, transport, UKT, kebutuhan kuliah, atau pemasukan yang lagi seret.",
          ),
          const SizedBox(height: 14),
          ChoiceRow(
            min: 1,
            max: 5,
            value: econ,
            labels: econLabels,
            onChanged: (v) => setState(() => econ = v),
            wrap: true,
          ),
          if (!econValid)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text(
                "Pilih salah satu dulu ya.",
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _shakeWrap(
          enabled: _shakeEconomy,
          child: econCard,
        ),
        const SizedBox(height: 12),
        _glassyCard(
          child: const Text(
            "Catatan: Ini skrining awal untuk membantu kamu memahami kondisi. Bukan diagnosis klinis.",
            style: TextStyle(
              fontSize: 13,
              height: 1.45,
              color: Color(0xFF5B5B5B),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _stepDass() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _sectionChip(
              "Terjawab: $answeredDass/21",
              icon: Icons.done_rounded,
            ),
            _sectionChip(
              "Skala: Tidak → Sangat sering",
              icon: Icons.tune_rounded,
            ),
          ],
        ),
        const SizedBox(height: 12),
        _glassyCard(
          child: const Text(
            "Untuk setiap pernyataan, pilih seberapa sering kamu mengalaminya dalam 1 minggu terakhir.",
            style: TextStyle(
              fontSize: 13,
              height: 1.45,
              color: Color(0xFF5B5B5B),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 14),
        ...List.generate(dassItems.length, (i) {
          final card = _glassyCard(
            key: _dassCardKeys[i],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${i + 1}. ${dassItems[i]}",
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 12),
                ChoiceRow(
                  min: 0,
                  max: 3,
                  value: dass[i],
                  labels: const [
                    "Tidak pernah",
                    "Kadang-kadang",
                    "Sering",
                    "Sangat sering",
                  ],
                  onChanged: (v) => setState(() => dass[i] = v),
                  wrap: true,
                ),
              ],
            ),
          );

          final shouldShake = _shakeDassIndex == i;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _shakeWrap(
              enabled: shouldShake,
              child: card,
            ),
          );
        }),
        if (!dassValid)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              "Masih ada yang belum diisi. Lengkapi dulu ya.",
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.w800),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: const Text("Aplikasi Skrining"),
        elevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _bgCtrl,
            builder: (_, __) {
              final t = _bgCtrl.value;
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: const Alignment(-1, -1),
                    end: const Alignment(1, 1),
                    colors: [
                      cs.primary.withOpacity(0.10 + (t * 0.05)),
                      cs.secondary.withOpacity(0.08),
                      Colors.white,
                    ],
                  ),
                ),
              );
            },
          ),
          Positioned(
            top: -80,
            right: -60,
            child: _Blob(color: cs.primary.withOpacity(0.20), size: 220),
          ),
          Positioned(
            bottom: -110,
            left: -70,
            child: _Blob(color: cs.secondary.withOpacity(0.16), size: 260),
          ),
          SafeArea(
            child: Column(
              children: [
                _header(context),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: ListView(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 120),
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 420),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            transitionBuilder: (child, anim) {
                              final offset = Tween<Offset>(
                                begin: const Offset(0.02, 0.02),
                                end: Offset.zero,
                              ).animate(anim);

                              return FadeTransition(
                                opacity: anim,
                                child: SlideTransition(
                                  position: offset,
                                  child: child,
                                ),
                              );
                            },
                            child: KeyedSubtree(
                              key: ValueKey(step),
                              child: step == 0 ? _stepEconomy() : _stepDass(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          child: _glassyCard(
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _goBack,
                    icon: Icon(
                      step == 0
                          ? Icons.close_rounded
                          : Icons.arrow_back_rounded,
                    ),
                    label: Text(step == 0 ? "Batal" : "Kembali"),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      side: BorderSide(color: cs.primary.withOpacity(0.25)),
                      foregroundColor: cs.primary,
                      textStyle: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _goNext,
                    icon: Icon(
                      step == 0
                          ? Icons.arrow_forward_rounded
                          : Icons.analytics_rounded,
                    ),
                    label: Text(step == 0 ? "Lanjut" : "Lihat Hasil"),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      backgroundColor: cs.primary,
                      foregroundColor: cs.onPrimary,
                      elevation: 0,
                      textStyle: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  final Color color;
  final double size;

  const _Blob({
    required this.color,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 30,
                offset: Offset(0, 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}