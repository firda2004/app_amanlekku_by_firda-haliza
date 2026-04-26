// lib/widgets/olr_section.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../widgets/risk_charts.dart';

class OLRSection extends StatefulWidget {
  final List<String> labels;
  final double economicX;

  final List<double> depP;
  final List<double> anxP;
  final List<double> strP;

  final String depPred;
  final String anxPred;
  final String strPred;

  final double depExp;
  final double anxExp;
  final double strExp;

  const OLRSection({
    super.key,
    required this.labels,
    required this.economicX,
    required this.depP,
    required this.anxP,
    required this.strP,
    required this.depPred,
    required this.anxPred,
    required this.strPred,
    required this.depExp,
    required this.anxExp,
    required this.strExp,
  });

  @override
  State<OLRSection> createState() => _OLRSectionState();
}

class _OLRSectionState extends State<OLRSection> with TickerProviderStateMixin {
  bool showDetail = false;

  // extra safe untuk Flutter Web debug (DevTools / emulation)
  bool get _webDebugSafe => kIsWeb && !kReleaseMode;

  String _labelForScore(double v) {
    if (v <= 2.0) return "Rendah";
    if (v <= 3.2) return "Sedang";
    return "Tinggi";
  }

  Color _colorForScore(double v) {
    if (v <= 2.0) return const Color(0xFF00DCA5);
    if (v <= 3.2) return const Color(0xFFFFD60A);
    return const Color(0xFFFF2D2D);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min, // ✅ penting untuk unbounded width
          children: [
            const Icon(Icons.trending_up_rounded, size: 18, color: Colors.black54),
            const SizedBox(width: 8),
            Flexible( // ✅ ganti Expanded
              fit: FlexFit.loose,
              child: Text(
                "Tekanan ekonomi: ${widget.economicX.toInt()}/5",
                style: const TextStyle(fontWeight: FontWeight.w900),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        _miniRow("Depresi", widget.depPred, widget.depExp, cs),
        _miniRow("Kecemasan", widget.anxPred, widget.anxExp, cs),
        _miniRow("Stres", widget.strPred, widget.strExp, cs),

        const SizedBox(height: 10),
        _toggleButton(cs),
        const SizedBox(height: 10),

        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topLeft,
          child: Visibility(
            visible: showDetail,
            maintainState: true,
            maintainAnimation: true,
            child: _detailBlock(),
          ),
        ),

        if (showDetail) ...[
          const SizedBox(height: 10),
          Text(
            "Catatan: persentase menunjukkan kemungkinan model pada tiap level.",
            style: TextStyle(
              color: Colors.black.withOpacity(0.55),
              height: 1.45,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ],
    );
  }

  Widget _toggleButton(ColorScheme cs) {
    final label = showDetail ? "Tutup rincian model" : "Lihat rincian model";
    final icon = showDetail ? Icons.expand_less_rounded : Icons.expand_more_rounded;

    final child = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black12),
        color: cs.primary.withOpacity(0.06),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: cs.primary),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w900)),
        ],
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => showDetail = !showDetail),
      child: _webDebugSafe
          ? child
          : MouseRegion(cursor: SystemMouseCursors.click, child: child),
    );
  }

  Widget _detailBlock() {
    // ✅ kasih size minimal biar gak pernah 0
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _boxed(
            child: RiskBarsCompact(
              labels: widget.labels,
              probs: widget.depP,
              title: "Depresi (model)",
              subtitle: "Skor perkiraan ${widget.depExp.toStringAsFixed(2)}/5 • ${_labelForScore(widget.depExp)}",
            ),
          ),
          const SizedBox(height: 14),
          _boxed(
            child: RiskBarsCompact(
              labels: widget.labels,
              probs: widget.anxP,
              title: "Kecemasan (model)",
              subtitle: "Skor perkiraan ${widget.anxExp.toStringAsFixed(2)}/5 • ${_labelForScore(widget.anxExp)}",
            ),
          ),
          const SizedBox(height: 14),
          _boxed(
            child: RiskBarsCompact(
              labels: widget.labels,
              probs: widget.strP,
              title: "Stres (model)",
              subtitle: "Skor perkiraan ${widget.strExp.toStringAsFixed(2)}/5 • ${_labelForScore(widget.strExp)}",
            ),
          ),
        ],
      ),
    );
  }

  Widget _boxed({required Widget child}) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 80),
      child: child,
    );
  }

  Widget _miniRow(String name, String pred, double exp, ColorScheme cs) {
    final levelLabel = _labelForScore(exp);
    final c = _colorForScore(exp);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min, // ✅ penting untuk unbounded width
        children: [
          SizedBox(
            width: 92,
            child: Text(name, style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: 6),

          Flexible( // ✅ ganti Expanded
            fit: FlexFit.loose,
            child: Text(
              "Prediksi: $pred",
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.black87),
            ),
          ),

          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              color: c.withOpacity(0.10),
              border: Border.all(color: c.withOpacity(0.25)),
            ),
            child: Text(
              "${exp.toStringAsFixed(2)} • $levelLabel",
              style: TextStyle(fontWeight: FontWeight.w900, color: c),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}