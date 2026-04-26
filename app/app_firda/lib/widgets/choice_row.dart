// lib/widgets/choice_row.dart
import 'dart:math' as math;
import 'package:flutter/material.dart';

class ChoiceRow extends StatelessWidget {
  final int min;
  final int max;
  final int? value;
  final List<String> labels;
  final ValueChanged<int> onChanged;

  /// Kalau opsi banyak, wrap lebih enak.
  final bool wrap;

  const ChoiceRow({
    super.key,
    required this.min,
    required this.max,
    required this.value,
    required this.labels,
    required this.onChanged,
    this.wrap = true,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final options = List.generate(max - min + 1, (i) => min + i);

    Widget chip(int v, String label) {
      final selected = value == v;

      return _GlossyChoiceChip(
        selected: selected,
        label: label,
        primary: cs.primary,
        onTap: () => onChanged(v),
      );
    }

    final children = <Widget>[
      for (int i = 0; i < options.length; i++) chip(options[i], labels[i]),
    ];

    if (wrap) {
      return Wrap(spacing: 12, runSpacing: 12, children: children);
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: children
            .expand((w) => [w, const SizedBox(width: 12)])
            .toList()
          ..removeLast(),
      ),
    );
  }
}

class _GlossyChoiceChip extends StatefulWidget {
  final bool selected;
  final String label;
  final Color primary;
  final VoidCallback onTap;

  const _GlossyChoiceChip({
    required this.selected,
    required this.label,
    required this.primary,
    required this.onTap,
  });

  @override
  State<_GlossyChoiceChip> createState() => _GlossyChoiceChipState();
}

class _GlossyChoiceChipState extends State<_GlossyChoiceChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 120),
    lowerBound: 0,
    upperBound: 1,
  );

  @override
  void dispose() {
    _pressCtrl.dispose();
    super.dispose();
  }

  void _down(TapDownDetails _) => _pressCtrl.forward();
  void _up([TapUpDetails? _]) => _pressCtrl.reverse();
  void _cancel() => _pressCtrl.reverse();

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    final p = widget.primary;

    // efek press: scale dikit
    final scale = Tween<double>(begin: 1, end: 0.97).animate(
      CurvedAnimation(parent: _pressCtrl, curve: Curves.easeOut),
    );

    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: _down,
      onTapUp: _up,
      onTapCancel: _cancel,
      child: AnimatedBuilder(
        animation: scale,
        builder: (_, __) {
          return Transform.scale(
            scale: scale.value,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected ? p.withOpacity(0.55) : Colors.black12,
                  width: selected ? 1.3 : 1.0,
                ),
                gradient: selected
                    ? LinearGradient(
                        colors: [
                          p.withOpacity(0.18),
                          p.withOpacity(0.06),
                          Colors.white.withOpacity(0.55),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : LinearGradient(
                        colors: [
                          Colors.white.withOpacity(0.95),
                          Colors.white.withOpacity(0.75),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                boxShadow: [
                  // shadow bawah (3D)
                  BoxShadow(
                    color: selected
                        ? p.withOpacity(0.20)
                        : const Color(0x14000000),
                    blurRadius: selected ? 18 : 16,
                    offset: const Offset(0, 10),
                  ),
                  // highlight atas (gloss)
                  const BoxShadow(
                    color: Color(0x33FFFFFF),
                    blurRadius: 0,
                    offset: Offset(0, -1),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? p : Colors.black26,
                      boxShadow: [
                        if (selected)
                          BoxShadow(
                            color: p.withOpacity(0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 6),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    widget.label,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.2,
                      color: selected ? p : Colors.black87,
                      fontSize: 14.5,
                    ),
                  ),
                  if (selected) ...[
                    const SizedBox(width: 8),
                    Transform.rotate(
                      angle: -math.pi / 10,
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        size: 16,
                        color: p.withOpacity(0.9),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}