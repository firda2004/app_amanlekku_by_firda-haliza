import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/respondent_identity.dart';
import '../widgets/stress_mascot.dart';
import 'input_page.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bgCtrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat(reverse: true);

  final TextEditingController _nameController = TextEditingController();

  RespondentIdentity? _respondent;
  bool _hasShownNameDialog = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!_hasShownNameDialog) {
        _hasShownNameDialog = true;
        await _showNameDialog();
      }
    });
  }

  Future<void> _showNameDialog() async {
    String? errorText;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            void saveName() {
              final fullName = _nameController.text.trim();

              if (fullName.isEmpty) {
                setModalState(() {
                  errorText = 'Nama lengkap wajib diisi';
                });
                return;
              }

              setState(() {
                _respondent = RespondentIdentity(fullName: fullName);
              });

              Navigator.of(dialogContext).pop();
            }

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Silakan masukkan nama lengkap kamu ✨',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Nama ini akan digunakan di proses input, hasil, export PDF, dan export CSV.',
                    style: TextStyle(height: 1.4),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _nameController,
                    autofocus: true,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      labelText: 'Nama Lengkap',
                      hintText: 'Contoh: Firda Haliza',
                      errorText: errorText,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onSubmitted: (_) => saveName(),
                  ),
                ],
              ),
              actions: [
                FilledButton(
                  onPressed: saveName,
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      body: Stack(
        children: [
          // ===== Animated glossy background (calm) =====
          AnimatedBuilder(
            animation: _bgCtrl,
            builder: (_, __) {
              final t = _bgCtrl.value; // 0..1
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: const Alignment(-1, -1),
                    end: const Alignment(1, 1),
                    colors: [
                      cs.primary.withOpacity(0.10 + (t * 0.05)),
                      cs.secondary.withOpacity(0.08),
                      cs.surface,
                    ],
                  ),
                ),
              );
            },
          ),

          // Soft blobs (3D-ish, not busy)
          Positioned(
            top: -90,
            right: -70,
            child: _Blob(size: 260, color: cs.primary.withOpacity(0.18)),
          ),
          Positioned(
            bottom: -120,
            left: -80,
            child: _Blob(size: 300, color: cs.secondary.withOpacity(0.14)),
          ),

          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _TopPillAnimated(cs: cs, bgCtrl: _bgCtrl),
                      const SizedBox(height: 12),

                      Expanded(
                        child: _GlassyCard(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // ===== Hero =====
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const WelcomeMascot(size: 90),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _respondent == null
                                                ? "Halo!"
                                                : "Halo, ${_respondent!.trimmedFullName}!",
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w900,
                                              color: cs.primary.withOpacity(
                                                0.95,
                                              ),
                                              letterSpacing: 0.2,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          const Text(
                                            "Selamat Datang",
                                            style: TextStyle(
                                              fontSize: 28,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: -0.6,
                                              height: 1.15,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          const Text(
                                            "Di Aplikasi analisis untuk memetakan kondisi depresi, kecemasan, dan stres Mahasiswa menggunakan DASS-21 serta faktor risiko tekanan ekonomi.",
                                            style: TextStyle(
                                              color: Colors.black54,
                                              height: 1.45,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          if (_respondent != null) ...[
                                            const SizedBox(height: 10),
                                            Wrap(
                                              spacing: 8,
                                              runSpacing: 8,
                                              children: [
                                                Chip(
                                                  avatar: const Icon(
                                                    Icons.person,
                                                    size: 18,
                                                  ),
                                                  label: Text(
                                                    _respondent!
                                                        .trimmedFullName,
                                                  ),
                                                ),
                                                ActionChip(
                                                  avatar: const Icon(
                                                    Icons.edit,
                                                    size: 18,
                                                  ),
                                                  label: const Text(
                                                    'Ubah Nama',
                                                  ),
                                                  onPressed: _showNameDialog,
                                                ),
                                              ],
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 18),

                                // ===== Sections =====
                                _SectionTitle(
                                  icon: Icons.psychology_alt_rounded,
                                  title: "Apa itu DASS-21?",
                                  accent: cs.primary,
                                ),
                                const SizedBox(height: 10),
                                _InfoBlock(
                                  tone: _InfoTone.primary,
                                  title:
                                      "DASS-21 (Depression, Anxiety, Stress Scales)",
                                  content:
                                      "Instrumen skrining berisi 21 pernyataan untuk mengukur tingkat gejala depresi, kecemasan, dan stres dalam 1 minggu terakhir. Hasilnya berupa skor dan kategori tingkat keparahan gejala (skrining, bukan diagnosis).",
                                ),

                                const SizedBox(height: 16),

                                _SectionTitle(
                                  icon: Icons.trending_up_rounded,
                                  title: "Apa itu Tekanan Ekonomi?",
                                  accent: cs.secondary,
                                ),
                                const SizedBox(height: 10),
                                _InfoBlock(
                                  tone: _InfoTone.secondary,
                                  title:
                                      "Konteks finansial yang kamu rasakan",
                                  content:
                                      "Tekanan ekonomi adalah persepsi beban finansial yang sedang kamu alami. Untuk mahasiswa, ini sering terkait biaya kos/kontrakan, uang makan, transport, UKT, kebutuhan kuliah, atau pemasukan yang tidak stabil. Nilai ini membantu membaca kondisi dalam konteks yang lebih realistis.",
                                ),

                                const SizedBox(height: 16),

                                _SectionTitle(
                                  icon: Icons.functions_rounded,
                                  title: "Apa itu Algoritma OLR?",
                                  accent: cs.primary,
                                ),
                                const SizedBox(height: 10),
                                _InfoBlock(
                                  tone: _InfoTone.neutral,
                                  title:
                                      "Ordinal Logistic Regression (OLR)",
                                  content:
                                      "OLR adalah model statistik untuk memprediksi peluang suatu kategori yang bersifat berurutan (misalnya: ringan → sedang → berat). Dalam aplikasi ini, OLR digunakan untuk mengaitkan tekanan ekonomi dengan estimasi risiko kategori gejala sebagai analisis pendukung, bukan pengganti penilaian klinis.",
                                ),

                                const SizedBox(height: 16),

                                _SectionTitle(
                                  icon: Icons.auto_graph_rounded,
                                  title:
                                      "Tentang data & pembelajaran model",
                                  accent: cs.secondary,
                                ),
                                const SizedBox(height: 10),
                                _InfoBlock(
                                  tone: _InfoTone.highlight,
                                  title:
                                      "Setiap input membantu dataset (data latih)",
                                  content:
                                      "Setiap data yang kamu input akan disimpan sebagai bagian dari dataset untuk pengembangan model/analisis penelitian. Tujuannya meningkatkan kualitas estimasi dan validasi model seiring bertambahnya data.",
                                ),

                                const SizedBox(height: 16),

                                // ===== Calm disclaimer =====
                                _Callout(
                                  icon: Icons.info_outline_rounded,
                                  title: "Catatan",
                                  content:
                                      "Aplikasi ini adalah skrining/risk dashboard, bukan diagnosis klinis. Jika hasil menunjukkan gejala berat/sangat berat atau kamu merasa tidak aman, pertimbangkan untuk menghubungi konselor kampus/psikolog.",
                                ),

                                const SizedBox(height: 18),

                                // ===== Primary CTA =====
                                _PrimaryCTA(
                                  label: "Mulai Skrining",
                                  subtitle:
                                      "Durasi ± 3–5 menit • Hasil langsung",
                                  onPressed: () async {
                                    if (_respondent == null ||
                                        !_respondent!.hasName) {
                                      await _showNameDialog();
                                      return;
                                    }

                                    if (!context.mounted) return;

                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => InputPage(
                                          respondent: _respondent!,
                                        ),
                                      ),
                                    );
                                  },
                                ),

                                const SizedBox(height: 14),

                                // ===== Footer =====
                                Center(
                                  child: Text(
                                    "Firda Haliza • Skripsi • 2026",
                                    style: TextStyle(
                                      color: Colors.black.withOpacity(0.45),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ===================== UI Components =====================

class _GlassyCard extends StatelessWidget {
  final Widget child;
  const _GlassyCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: Colors.white.withOpacity(0.60)),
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
          child: child,
        ),
      ),
    );
  }
}

class _TopPillAnimated extends StatelessWidget {
  final ColorScheme cs;
  final AnimationController bgCtrl;
  const _TopPillAnimated({required this.cs, required this.bgCtrl});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: bgCtrl,
      builder: (_, __) {
        final t = bgCtrl.value;
        return Transform.translate(
          offset: Offset(0, -1 + (t * 2)), // subtle float
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Colors.white.withOpacity(0.65)),
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.75),
                  Colors.white.withOpacity(0.55),
                ],
              ),
              boxShadow: const [
                BoxShadow(
                  blurRadius: 18,
                  offset: Offset(0, 10),
                  color: Color(0x14000000),
                )
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.psychology_alt_rounded, color: cs.primary),
                const SizedBox(width: 10),
                const Text(
                  "Riset • DASS-21 • OLR",
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color accent;

  const _SectionTitle({
    required this.icon,
    required this.title,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              colors: [
                accent.withOpacity(0.18),
                accent.withOpacity(0.06),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: accent.withOpacity(0.18)),
          ),
          child: Icon(icon, size: 18, color: accent.withOpacity(0.95)),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
        ),
      ],
    );
  }
}

enum _InfoTone { primary, secondary, neutral, highlight }

class _InfoBlock extends StatelessWidget {
  final _InfoTone tone;
  final String title;
  final String content;

  const _InfoBlock({
    required this.tone,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    Color accent;
    Color bg;

    switch (tone) {
      case _InfoTone.primary:
        accent = cs.primary;
        bg = cs.primary.withOpacity(0.06);
        break;

      case _InfoTone.secondary:
        accent = cs.secondary;
        bg = cs.secondary.withOpacity(0.06);
        break;

      case _InfoTone.highlight:
        accent = const Color(0xFF0F766E);
        bg = accent.withOpacity(0.06);
        break;

      case _InfoTone.neutral:
        accent = Colors.black54;
        bg = Colors.black.withOpacity(0.04);
        break;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: bg,
        border: Border.all(color: accent.withOpacity(0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 14.5,
              letterSpacing: -0.2,
              color: accent == Colors.black54 ? Colors.black87 : accent,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            content,
            style: const TextStyle(
              color: Colors.black54,
              height: 1.45,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _Callout extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;

  const _Callout({
    required this.icon,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.white.withOpacity(0.55),
        border: Border.all(color: cs.primary.withOpacity(0.15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: cs.primary.withOpacity(0.9)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(
                  content,
                  style: const TextStyle(
                    color: Colors.black54,
                    height: 1.45,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryCTA extends StatelessWidget {
  final String label;
  final String subtitle;
  final VoidCallback onPressed;

  const _PrimaryCTA({
    required this.label,
    required this.subtitle,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: cs.primary.withOpacity(0.22),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: cs.primary,
          foregroundColor: cs.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.play_arrow_rounded, size: 26),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: cs.onPrimary.withOpacity(0.85),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.arrow_forward_rounded),
          ],
        ),
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  final double size;
  final Color color;

  const _Blob({required this.size, required this.color});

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