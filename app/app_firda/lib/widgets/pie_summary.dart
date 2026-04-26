import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class PieSummary extends StatelessWidget {
  final int normal;
  final int ringan;
  final int sedang;
  final int berat;
  final int sangatBerat;

  const PieSummary({
    super.key,
    required this.normal,
    required this.ringan,
    required this.sedang,
    required this.berat,
    required this.sangatBerat,
  });

  @override
  Widget build(BuildContext context) {
    final total = normal + ringan + sedang + berat + sangatBerat;
    if (total == 0) return const SizedBox.shrink();

    final sections = <PieChartSectionData>[
      _sec(context, normal, 'Normal'),
      _sec(context, ringan, 'Ringan'),
      _sec(context, sedang, 'Sedang'),
      _sec(context, berat, 'Berat'),
      _sec(context, sangatBerat, 'Sangat'),
    ].where((s) => s.value > 0).toList();

    // ✅ Paksa ukuran pasti + disable touch
    return SizedBox(
      width: double.infinity,
      height: 170,
      child: IgnorePointer( // <- penting: biar ga ada hit test sama sekali
        ignoring: true,
        child: PieChart(
          PieChartData(
            pieTouchData: PieTouchData(enabled: false), // <- penting: matikan touch internal fl_chart
            centerSpaceRadius: 44,
            sectionsSpace: 2,
            sections: sections,
          ),
          swapAnimationDuration: const Duration(milliseconds: 0), // <- optional: bikin makin stabil
        ),
      ),
    );
  }

  PieChartSectionData _sec(BuildContext context, int v, String title) {
    final cs = Theme.of(context).colorScheme;

    Color c;
    switch (title) {
      case 'Normal':
        c = Colors.green;
        break;
      case 'Ringan':
        c = Colors.lightGreen;
        break;
      case 'Sedang':
        c = Colors.amber;
        break;
      case 'Berat':
        c = Colors.orange;
        break;
      default:
        c = Colors.red;
    }

    return PieChartSectionData(
      value: v.toDouble(),
      title: '',
      radius: 46,
      color: c,
      // badgeWidget aman, tapi biar ga ikut hit-test juga (karena sudah IgnorePointer di atas)
      badgeWidget: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: cs.surface.withOpacity(0.9),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.black12),
        ),
        child: Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
      ),
      badgePositionPercentageOffset: 1.25,
    );
  }
}