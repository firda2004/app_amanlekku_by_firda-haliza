import 'package:flutter/material.dart';

class ProbBars extends StatelessWidget {
  final List<String> labels;
  final List<double> probs; // length 5

  const ProbBars({super.key, required this.labels, required this.probs});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      children: List.generate(labels.length, (i) {
        final p = probs[i].clamp(0.0, 1.0);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              SizedBox(
                width: 120,
                child: Text(labels[i], style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              Expanded(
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
                child: Text("${(p * 100).toStringAsFixed(1)}%"),
              ),
            ],
          ),
        );
      }),
    );
  }
}