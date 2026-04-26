// lib/widgets/stress_mascot.dart
import 'dart:math';
import 'package:flutter/material.dart';

/// ===========================================================
/// MoodMascot: emoji-face 3D-ish (tanpa assets), ekspresif + animasi.
/// Level:
/// 1-2: happy + blush
/// 3  : neutral
/// 4  : sad
/// 5  : very sad + tear + little shake
/// ===========================================================
class MoodMascot extends StatefulWidget {
  final int level; // 1..5
  final double size; // default 92
  const MoodMascot({super.key, required this.level, this.size = 92});

  @override
  State<MoodMascot> createState() => _MoodMascotState();
}

class _MoodMascotState extends State<MoodMascot> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lvl = widget.level.clamp(1, 5);

    // makin berat makin "gelisah"
    final wobbleAmp = 0.25 + (lvl - 1) * 0.18;
    final floatAmp = 1.8 + (lvl - 1) * 1.0;
    final scaleAmp = 0.012 + (lvl - 1) * 0.003;

    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final t = _c.value;
        final wobble = sin(t * pi * 2) * wobbleAmp;
        final floatY = sin(t * pi * 2) * floatAmp;
        final scale = 1.0 + sin(t * pi) * scaleAmp;

        // extra shake kecil untuk level 5
        final shakeX = (lvl == 5) ? (sin(t * pi * 8) * 1.8) : 0.0;

        return Transform.translate(
          offset: Offset(shakeX, -floatY),
          child: Transform.scale(
            scale: scale,
            child: Transform.rotate(
              angle: wobble * 0.02,
              child: CustomPaint(
                size: Size.square(widget.size),
                painter: _Emoji3DPainter(level: lvl),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Emoji3DPainter extends CustomPainter {
  final int level;
  _Emoji3DPainter({required this.level});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final c = Offset(w / 2, h / 2);
    final r = min(w, h) * 0.44;

    // ===== 3D face base =====
    final faceRect = Rect.fromCircle(center: c, radius: r);
    final facePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.25, -0.35),
        radius: 1.1,
        colors: const [
          Color(0xFFFFF7B2),
          Color(0xFFFFE14D),
          Color(0xFFF3B51A),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(faceRect);

    // shadow under face
    final shadowPaint = Paint()..color = Colors.black.withOpacity(0.12);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(c.dx, c.dy + r * 1.02),
        width: r * 1.6,
        height: r * 0.45,
      ),
      shadowPaint,
    );

    // face circle
    canvas.drawCircle(c, r, facePaint);

    // glossy highlight
    final gloss = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.55),
        radius: 0.9,
        colors: [
          Colors.white.withOpacity(0.85),
          Colors.white.withOpacity(0.0),
        ],
        stops: const [0.0, 1.0],
      ).createShader(faceRect);
    canvas.drawCircle(Offset(c.dx - r * 0.18, c.dy - r * 0.24), r * 0.78, gloss);

    // subtle border
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.black.withOpacity(0.10);
    canvas.drawCircle(c, r, borderPaint);

    // ===== eyes =====
    final eyeFill = Paint()..color = const Color(0xFF2B2B2B);
    final eyeWhite = Paint()..color = Colors.white.withOpacity(0.9);

    final eyeY = c.dy - r * 0.10;
    final eyeDX = r * 0.30;
    final eyeRadius = (level <= 2) ? r * 0.055 : r * 0.06;

    final leftEye = Offset(c.dx - eyeDX, eyeY);
    final rightEye = Offset(c.dx + eyeDX, eyeY);

    if (level <= 2) {
      // squint arcs
      final arcPaint = Paint()
        ..color = const Color(0xFF2B2B2B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      final arcW = r * 0.22;
      final arcH = r * 0.14;
      canvas.drawArc(Rect.fromCenter(center: leftEye, width: arcW, height: arcH), pi, pi, false, arcPaint);
      canvas.drawArc(Rect.fromCenter(center: rightEye, width: arcW, height: arcH), pi, pi, false, arcPaint);
    } else {
      canvas.drawCircle(leftEye, eyeRadius, eyeFill);
      canvas.drawCircle(rightEye, eyeRadius, eyeFill);
      canvas.drawCircle(
        Offset(leftEye.dx - eyeRadius * 0.4, leftEye.dy - eyeRadius * 0.4),
        eyeRadius * 0.35,
        eyeWhite,
      );
      canvas.drawCircle(
        Offset(rightEye.dx - eyeRadius * 0.4, rightEye.dy - eyeRadius * 0.4),
        eyeRadius * 0.35,
        eyeWhite,
      );
    }

    // blush for level 1-2
    if (level <= 2) {
      final blushPaint = Paint()..color = const Color(0xFFFF6FAE).withOpacity(0.26);
      canvas.drawCircle(Offset(c.dx - r * 0.48, c.dy + r * 0.02), r * 0.13, blushPaint);
      canvas.drawCircle(Offset(c.dx + r * 0.48, c.dy + r * 0.02), r * 0.13, blushPaint);
    }

    // eyebrows for 4-5
    if (level >= 4) {
      final brow = Paint()
        ..color = const Color(0xFF2B2B2B).withOpacity(0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      final y = c.dy - r * 0.24;
      canvas.drawLine(Offset(c.dx - r * 0.46, y), Offset(c.dx - r * 0.22, y - r * 0.06), brow);
      canvas.drawLine(Offset(c.dx + r * 0.46, y), Offset(c.dx + r * 0.22, y - r * 0.06), brow);
    }

    // mouth
    final mouthPaint = Paint()
      ..color = const Color(0xFF2B2B2B).withOpacity(0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final mouth = Path();
    if (level <= 2) {
      mouth.moveTo(c.dx - r * 0.36, c.dy + r * 0.18);
      mouth.quadraticBezierTo(c.dx, c.dy + r * 0.42, c.dx + r * 0.36, c.dy + r * 0.18);
      canvas.drawPath(mouth, mouthPaint);
    } else if (level == 3) {
      canvas.drawLine(
        Offset(c.dx - r * 0.26, c.dy + r * 0.28),
        Offset(c.dx + r * 0.26, c.dy + r * 0.28),
        mouthPaint,
      );
    } else {
      mouth.moveTo(c.dx - r * 0.34, c.dy + r * 0.42);
      mouth.quadraticBezierTo(c.dx, c.dy + r * 0.18, c.dx + r * 0.34, c.dy + r * 0.42);
      canvas.drawPath(mouth, mouthPaint);
    }

    // tear drop for level 5
    if (level == 5) {
      final tearPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF60A5FA).withOpacity(0.9),
            const Color(0xFF38BDF8).withOpacity(0.6),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h));

      final tearCenter = Offset(c.dx + r * 0.40, c.dy + r * 0.12);
      final tear = Path()
        ..moveTo(tearCenter.dx, tearCenter.dy - r * 0.06)
        ..quadraticBezierTo(
          tearCenter.dx + r * 0.10,
          tearCenter.dy + r * 0.06,
          tearCenter.dx,
          tearCenter.dy + r * 0.18,
        )
        ..quadraticBezierTo(
          tearCenter.dx - r * 0.10,
          tearCenter.dy + r * 0.06,
          tearCenter.dx,
          tearCenter.dy - r * 0.06,
        );
      canvas.drawPath(tear, tearPaint);
    }

    // sparkle for level 1
    if (level == 1) {
      final spark = Paint()..color = Colors.white.withOpacity(0.9);
      final s = Offset(c.dx - r * 0.55, c.dy - r * 0.42);
      canvas.drawCircle(s, r * 0.04, spark);
      canvas.drawCircle(Offset(s.dx + r * 0.08, s.dy + r * 0.02), r * 0.02, spark);
    }
  }

  @override
  bool shouldRepaint(covariant _Emoji3DPainter oldDelegate) => oldDelegate.level != level;
}

/// ===========================================================
/// WelcomeMascot: emoji 3D senyum + tangan emoji 👋 (tanpa lengan)
/// dan motion lines (kayak icon waving).
/// ===========================================================
class WelcomeMascot extends StatefulWidget {
  final double size;
  const WelcomeMascot({super.key, this.size = 92});

  @override
  State<WelcomeMascot> createState() => _WelcomeMascotState();
}

class _WelcomeMascotState extends State<WelcomeMascot> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final t = _c.value;
        final wave = sin(t * pi * 2) * 0.55;
        final floatY = sin(t * pi * 2) * 2.5;
        final scale = 1.0 + sin(t * pi) * 0.015;

        return Transform.translate(
          offset: Offset(0, -floatY),
          child: Transform.scale(
            scale: scale,
            child: CustomPaint(
              size: Size.square(widget.size),
              painter: _WelcomeEmojiPainter(wave: wave),
            ),
          ),
        );
      },
    );
  }
}

class _WelcomeEmojiPainter extends CustomPainter {
  final double wave;
  _WelcomeEmojiPainter({required this.wave});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final c = Offset(w / 2, h / 2);
    final r = min(w, h) * 0.44;

    // shadow
    final shadowPaint = Paint()..color = Colors.black.withOpacity(0.10);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(c.dx, c.dy + r * 1.02), width: r * 1.6, height: r * 0.45),
      shadowPaint,
    );

    // face 3D
    final faceRect = Rect.fromCircle(center: c, radius: r);
    final facePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.25, -0.35),
        radius: 1.1,
        colors: const [
          Color(0xFFFFF7B2),
          Color(0xFFFFE14D),
          Color(0xFFF3B51A),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(faceRect);
    canvas.drawCircle(c, r, facePaint);

    // glossy highlight
    final gloss = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.55),
        radius: 0.9,
        colors: [
          Colors.white.withOpacity(0.85),
          Colors.white.withOpacity(0.0),
        ],
        stops: const [0.0, 1.0],
      ).createShader(faceRect);
    canvas.drawCircle(Offset(c.dx - r * 0.18, c.dy - r * 0.24), r * 0.78, gloss);

    // border
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.black.withOpacity(0.10);
    canvas.drawCircle(c, r, borderPaint);

    // eyes (happy squint)
    final arcPaint = Paint()
      ..color = const Color(0xFF2B2B2B).withOpacity(0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final leftEye = Offset(c.dx - r * 0.30, c.dy - r * 0.10);
    final rightEye = Offset(c.dx + r * 0.30, c.dy - r * 0.10);
    canvas.drawArc(Rect.fromCenter(center: leftEye, width: r * 0.22, height: r * 0.14), pi, pi, false, arcPaint);
    canvas.drawArc(Rect.fromCenter(center: rightEye, width: r * 0.22, height: r * 0.14), pi, pi, false, arcPaint);

    // blush
    final blushPaint = Paint()..color = const Color(0xFFFF6FAE).withOpacity(0.25);
    canvas.drawCircle(Offset(c.dx - r * 0.48, c.dy + r * 0.02), r * 0.13, blushPaint);
    canvas.drawCircle(Offset(c.dx + r * 0.48, c.dy + r * 0.02), r * 0.13, blushPaint);

    // smile
    final mouthPaint = Paint()
      ..color = const Color(0xFF2B2B2B).withOpacity(0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final mouth = Path()
      ..moveTo(c.dx - r * 0.36, c.dy + r * 0.16)
      ..quadraticBezierTo(c.dx, c.dy + r * 0.40, c.dx + r * 0.36, c.dy + r * 0.16);
    canvas.drawPath(mouth, mouthPaint);

    // sparkle
    final spark = Paint()..color = Colors.white.withOpacity(0.9);
    final s = Offset(c.dx - r * 0.55, c.dy - r * 0.42);
    canvas.drawCircle(s, r * 0.04, spark);
    canvas.drawCircle(Offset(s.dx + r * 0.08, s.dy + r * 0.02), r * 0.02, spark);

    // ===== HAND 👋 (NO ARM) + MOTION LINES =====
    final pivot = Offset(c.dx + r * 0.72, c.dy - r * 0.02);

    canvas.save();
    canvas.translate(pivot.dx, pivot.dy);
    canvas.rotate(wave * 0.55);
    canvas.translate(-pivot.dx, -pivot.dy);

    final handRect = Rect.fromCenter(
      center: Offset(pivot.dx, pivot.dy),
      width: r * 0.72,
      height: r * 0.78,
    );

    final handPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.25, -0.35),
        radius: 1.2,
        colors: const [
          Color(0xFFFFE780),
          Color(0xFFF2C21A),
          Color(0xFFE0A90E),
        ],
        stops: const [0.0, 0.6, 1.0],
      ).createShader(handRect);

    final outline = Paint()
      ..color = Colors.black.withOpacity(0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    // palm
    final palm = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(pivot.dx, pivot.dy + r * 0.06),
        width: r * 0.50,
        height: r * 0.42,
      ),
      Radius.circular(r * 0.18),
    );
    canvas.drawRRect(palm, handPaint);
    canvas.drawRRect(palm, outline);

    // fingers
    final fingers = <RRect>[
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(pivot.dx - r * 0.18, pivot.dy - r * 0.20), width: r * 0.12, height: r * 0.36),
        Radius.circular(r * 0.10),
      ),
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(pivot.dx - r * 0.06, pivot.dy - r * 0.24), width: r * 0.12, height: r * 0.40),
        Radius.circular(r * 0.10),
      ),
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(pivot.dx + r * 0.06, pivot.dy - r * 0.24), width: r * 0.12, height: r * 0.40),
        Radius.circular(r * 0.10),
      ),
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(pivot.dx + r * 0.18, pivot.dy - r * 0.20), width: r * 0.12, height: r * 0.36),
        Radius.circular(r * 0.10),
      ),
    ];
    for (final f in fingers) {
      canvas.drawRRect(f, handPaint);
      canvas.drawRRect(f, outline);
    }

    // thumb
    final thumb = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(pivot.dx - r * 0.22, pivot.dy + r * 0.10),
        width: r * 0.16,
        height: r * 0.26,
      ),
      Radius.circular(r * 0.10),
    );
    canvas.drawRRect(thumb, handPaint);
    canvas.drawRRect(thumb, outline);

    // glossy highlight on hand
    final handGloss = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.45, -0.60),
        radius: 1.0,
        colors: [
          Colors.white.withOpacity(0.30),
          Colors.white.withOpacity(0.0),
        ],
        stops: const [0.0, 1.0],
      ).createShader(handRect);
    canvas.drawCircle(Offset(pivot.dx - r * 0.08, pivot.dy - r * 0.02), r * 0.28, handGloss);

    canvas.restore();

    // motion lines
    final m = Paint()
      ..color = Colors.black.withOpacity(0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCenter(center: Offset(c.dx + r * 1.05, c.dy - r * 0.14), width: r * 0.36, height: r * 0.30),
      -0.6,
      0.9,
      false,
      m,
    );
    canvas.drawArc(
      Rect.fromCenter(center: Offset(c.dx + r * 1.10, c.dy + r * 0.02), width: r * 0.42, height: r * 0.36),
      -0.6,
      0.9,
      false,
      m,
    );
  }

  @override
  bool shouldRepaint(covariant _WelcomeEmojiPainter oldDelegate) => oldDelegate.wave != wave;
}