// lib/widgets/risk_charts.dart
import 'package:flutter/material.dart';

double _finiteBarWidth(BuildContext context, double usedWidth) {
  final screenW = MediaQuery.sizeOf(context).width;
  // sisa lebar untuk progressbar
  final w = screenW - usedWidth;
  // clamp biar tidak terlalu kecil / besar
  return w.clamp(120.0, 260.0);
}

class ProbBars extends StatelessWidget {
  final List<String> labels;
  final List<double> probs; // length 5

  const ProbBars({super.key, required this.labels, required this.probs});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    // perkiraan lebar yg dipakai oleh label + persen + spacing
    final barW = _finiteBarWidth(context, 120 + 56 + 10 + 10);

    return Column(
      children: List.generate(labels.length, (i) {
        final p = probs[i].clamp(0.0, 1.0);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min, // shrink wrap
            children: [
              SizedBox(
                width: 120,
                child: Text(labels[i], style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 10),

              // ✅ PAKSA width FINITE
              SizedBox(
                width: barW,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: p,
                    minHeight: 10,
                    backgroundColor: Colors.black12,
                    valueColor: AlwaysStoppedAnimation(cs.primary),
                  ),
                ),
              ),

              const SizedBox(width: 10),
              SizedBox(
                width: 56,
                child: Text(
                  "${(p * 100).toStringAsFixed(1)}%",
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class RiskBarsCompact extends StatelessWidget {
  final List<String> labels;
  final List<double> probs;
  final String title;
  final String subtitle;

  const RiskBarsCompact({
    super.key,
    required this.labels,
    required this.probs,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    // perkiraan lebar yg dipakai oleh label + persen + spacing
    final barW = _finiteBarWidth(context, 86 + 56 + 10 + 10);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
        const SizedBox(height: 2),
        Text(subtitle, style: const TextStyle(color: Colors.black54)),
        const SizedBox(height: 10),

        ...List.generate(labels.length, (i) {
          final p = probs[i].clamp(0.0, 1.0);

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min, // shrink wrap
              children: [
                SizedBox(
                  width: 86,
                  child: Text(labels[i], style: const TextStyle(fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 10),

                // ✅ PAKSA width FINITE (ini yang ngilangin "Infinity width")
                SizedBox(
                  width: barW,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: p,
                      minHeight: 10,
                      backgroundColor: Colors.black12,
                      valueColor: AlwaysStoppedAnimation(cs.primary),
                    ),
                  ),
                ),

                const SizedBox(width: 10),
                SizedBox(
                  width: 56,
                  child: Text(
                    "${(p * 100).toStringAsFixed(1)}%",
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}