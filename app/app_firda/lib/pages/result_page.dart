import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/model_loader.dart';
import '../utils/export_dataset_share.dart';
import '../utils/export_report.dart';
import '../utils/pdf_saver.dart';
import '../widgets/olr_section.dart';
import '../widgets/stress_mascot.dart';

class ResultPage extends StatefulWidget {
  final ModelPack pack;
  final double economicX;
  final List<int> dassAnswers;
  final String userName;

  const ResultPage({
    super.key,
    required this.pack,
    required this.economicX,
    required this.dassAnswers,
    required this.userName,
  });

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage>
    with SingleTickerProviderStateMixin {
  static const stressIdx = [1, 6, 8, 11, 12, 14, 18];
  static const anxietyIdx = [2, 4, 7, 9, 15, 19, 20];
  static const depresIdx = [3, 5, 10, 13, 16, 17, 21];

  late final AnimationController _bgCtrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  )..repeat(reverse: true);

  bool _saving = false;
  bool _exportingDataset = false;
  bool _isScrolling = false;

  @override
  void dispose() {
    _bgCtrl.dispose();
    super.dispose();
  }

  // ===================== name helpers =====================
  String get _cleanUserName => widget.userName.trim();

  String get _displayUserName =>
      _cleanUserName.isEmpty ? "Mahasiswa" : _cleanUserName;

  String get _safeUserFileName {
    if (_cleanUserName.isEmpty) return "User";

    final cleaned = _cleanUserName
        .replaceAll(RegExp(r'[^a-zA-Z0-9_\- ]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    return cleaned.isEmpty ? "User" : cleaned;
  }

  // ===================== platform safety =====================
  bool get _isDesktop =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.macOS ||
          defaultTargetPlatform == TargetPlatform.linux);

  bool get _webDebugSafe => kIsWeb && !kReleaseMode;

  bool get _disableBlurInThisBuild => !kReleaseMode && (_isDesktop || kIsWeb);

  // ===================== scoring helpers =====================
  int _sumByIdx(List<int> idxs) {
    int s = 0;
    for (final i in idxs) {
      s += widget.dassAnswers[i - 1];
    }
    return s * 2;
  }

  String _catDep(int s) => (s <= 9)
      ? "Normal"
      : (s <= 13)
          ? "Ringan"
          : (s <= 20)
              ? "Sedang"
              : (s <= 27)
                  ? "Berat"
                  : "Sangat Berat";

  String _catAnx(int s) => (s <= 7)
      ? "Normal"
      : (s <= 9)
          ? "Ringan"
          : (s <= 14)
              ? "Sedang"
              : (s <= 19)
                  ? "Berat"
                  : "Sangat Berat";

  String _catStr(int s) => (s <= 14)
      ? "Normal"
      : (s <= 18)
          ? "Ringan"
          : (s <= 25)
              ? "Sedang"
              : (s <= 33)
                  ? "Berat"
                  : "Sangat Berat";

  int _level(String cat) {
    switch (cat) {
      case "Normal":
        return 1;
      case "Ringan":
        return 2;
      case "Sedang":
        return 3;
      case "Berat":
        return 4;
      default:
        return 5;
    }
  }

  double _expected(List<double> p) {
    double s = 0;
    for (int i = 0; i < p.length; i++) {
      s += (i + 1) * p[i];
    }
    return s;
  }

  String _finalLabel(int lvl) {
    switch (lvl) {
      case 1:
        return "Normal";
      case 2:
        return "Ringan";
      case 3:
        return "Sedang";
      case 4:
        return "Berat";
      default:
        return "Sangat Berat";
    }
  }

  String _headlineSimple(int lvl) {
    switch (lvl) {
      case 1:
        return "Kondisi relatif aman ya";
      case 2:
        return "Perlu dijaga, tapi masih terkendali kok";
      case 3:
        return "Mulai mengganggu — perlu perhatian nih";
      case 4:
        return "Cukup berat — sebaiknya cari dukungan";
      default:
        return "Berat — coba cari bantuan profesional ya!";
    }
  }

  String _guidanceSimple({required int finalLvl}) {
    if (finalLvl >= 5) {
      return "Hasil kamu cukup berat. Kalau kamu merasa kewalahan, "
          "coba hubungi konselor kampus/psikolog. "
          "Kalau belum siap, cerita dulu ke orang yang kamu percaya.";
    }
    if (finalLvl == 4) {
      return "Bebannya cukup berat. Coba kurangi beban yang bisa dikurangi "
          "(tugas/jadwal/pengeluaran) dan minta dukungan orang terdekat. "
          "Kalau berlanjut, pertimbangkan konselor kampus/psikolog.";
    }
    if (finalLvl == 3) {
      return "Mulai mengganggu. Coba jaga 3 hal dulu: tidur, makan teratur, dan gerak ringan. "
          "Kurangi pemicu stres yang bisa kamu kontrol.";
    }
    return "Masih cukup terkendali. Tetap jaga tidur, makan, dan istirahat. "
        "Kalau mulai terasa berat, kamu bisa skrining ulang kapan saja.";
  }

  // ===================== color system =====================
  Color _severityColor(int lvl) {
    switch (lvl) {
      case 1:
        return const Color(0xFF00DCA5);
      case 2:
        return const Color(0xFF2DD4BF);
      case 3:
        return const Color(0xFFFFD60A);
      case 4:
        return const Color(0xFFFF4D9D);
      default:
        return const Color(0xFFFF2D2D);
    }
  }

  Color _riskColor(double v) {
    if (v <= 2.0) return const Color(0xFF00DCA5);
    if (v <= 3.2) return const Color(0xFFFFD60A);
    return const Color(0xFFFF2D2D);
  }

  // ===================== penjelasan angka =====================
  String _riskShortLabel(double v) {
    if (v < 1.6) return "cenderung Normal";
    if (v < 2.6) return "cenderung Ringan";
    if (v < 3.6) return "cenderung Sedang";
    if (v < 4.6) return "cenderung Berat";
    return "cenderung Sangat Berat";
  }

  String _riskOneLineMeaning(double v) {
    return "Angka ini skala 1–5. Makin dekat 1 = makin rendah risiko kamu buat depresi, "
        "kecemasan, dan stres, makin dekat 5 = makin tinggi.";
  }

  String _riskVeryShortNote() {
    return "Ini bukan diagnosis. Ini hanya perkiraan berdasarkan tekanan ekonomi.";
  }

  // ===================== DATASET export/share =====================
  Future<void> _exportDatasetCsv() async {
    if (_exportingDataset) return;
    setState(() => _exportingDataset = true);

    try {
      final ts = DateTime.now().millisecondsSinceEpoch;
      final saved = await ExportDatasetShare.exportCombinedCsvToLocal(
        fileNamePrefix: 'dataset_actor_only_$ts',
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            saved == null
                ? 'Dataset masih kosong.'
                : (kIsWeb
                    ? 'CSV berhasil diunduh: $saved'
                    : 'CSV tersimpan:\n$saved'),
          ),
          duration: const Duration(seconds: 6),
        ),
      );
    } catch (e, st) {
      debugPrint("Export dataset error: $e");
      debugPrintStack(stackTrace: st);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal export dataset: $e')),
      );
    } finally {
      if (mounted) setState(() => _exportingDataset = false);
    }
  }

  Future<void> _shareDatasetCsv() async {
    if (_exportingDataset) return;
    setState(() => _exportingDataset = true);

    try {
      final ts = DateTime.now().millisecondsSinceEpoch;
      final shared = await ExportDatasetShare.shareCombinedCsv(
        fileNamePrefix: 'dataset_actor_only_$ts',
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            shared == null
                ? 'Dataset masih kosong.'
                : (kIsWeb
                    ? 'CSV berhasil diunduh: $shared'
                    : 'Berhasil: $shared'),
          ),
          duration: const Duration(seconds: 6),
        ),
      );
    } catch (e, st) {
      debugPrint("Share dataset error: $e");
      debugPrintStack(stackTrace: st);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal share dataset: $e')),
      );
    } finally {
      if (mounted) setState(() => _exportingDataset = false);
    }
  }

  // ===================== PDF download-only =====================
  Future<void> _downloadPdf({
    required int economicX,
    required int depScore,
    required int anxScore,
    required int strScore,
    required String depCat,
    required String anxCat,
    required String strCat,
    required double finalScore,
    required String finalLabel,
    required double avgDass,
    required double avgRisk,
  }) async {
    if (_saving) return;
    setState(() => _saving = true);

    try {
      final ts = DateTime.now().millisecondsSinceEpoch;

      final bytes = await ExportReport.buildPdfBytes(
        watermarkText: "Skripsi • Firda Haliza (2209010211) • UMSU • build:$ts",
        userName: _cleanUserName,
        economicX: economicX,
        depScore: depScore,
        anxScore: anxScore,
        strScore: strScore,
        depCat: depCat,
        anxCat: anxCat,
        strCat: strCat,
        finalScore: finalScore,
        finalLabel: finalLabel,
        avgDass: avgDass,
        avgRisk: avgRisk,
      );

      final fileName = "Laporan_Hasil_Analisis_${_safeUserFileName}_$ts.pdf";
      final savedPathOrName = await savePdfBytes(
        bytes: bytes,
        fileName: fileName,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            kIsWeb
                ? "PDF berhasil diunduh: $fileName"
                : "PDF tersimpan:\n${savedPathOrName ?? '(lokasi tidak diketahui)'}",
          ),
          duration: const Duration(seconds: 6),
        ),
      );
    } catch (e, st) {
      debugPrint("PDF error: $e");
      debugPrintStack(stackTrace: st);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal membuat/menyimpan PDF: $e")),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // ===================== small UI helpers =====================
  String _todayLabel() {
    final now = DateTime.now();
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "Mei",
      "Jun",
      "Jul",
      "Agu",
      "Sep",
      "Okt",
      "Nov",
      "Des",
    ];
    return "${now.day} ${months[now.month - 1]} ${now.year}";
  }

  Widget _softChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: Colors.black.withOpacity(0.04),
        border: Border.all(color: Colors.black.withOpacity(0.10)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.black54),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 240),
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pageHeader({required String userName}) {
    final name = userName.trim();
    final who = name.isEmpty ? "Mahasiswa" : name;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Kesimpulan",
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _softChip(Icons.person_rounded, who),
            _softChip(Icons.today_rounded, _todayLabel()),
            _softChip(Icons.verified_user_rounded, "Skrining (bukan diagnosis)"),
          ],
        ),
        const SizedBox(height: 10),
        const Text(
          "Berikut ini hasil analisis tingkat depresi, kecemasan, dan stres berdasarkan tekanan ekonomi yang diperoleh.",
          style: TextStyle(
            color: Colors.black54,
            fontWeight: FontWeight.w600,
            height: 1.35,
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(IconData icon, String title, Color accent) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(
              colors: [accent.withOpacity(0.28), accent.withOpacity(0.08)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: accent.withOpacity(0.24)),
          ),
          child: Icon(icon, size: 18, color: accent.withOpacity(0.95)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
          ),
        ),
      ],
    );
  }

  Widget _pill({required String text, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: color.withOpacity(0.12),
        border: Border.all(color: color.withOpacity(0.26)),
      ),
      child: Text(
        text,
        style: TextStyle(fontWeight: FontWeight.w900, color: color),
      ),
    );
  }

  Widget _metricTile({
    required String label,
    required String value,
    required Color color,
    IconData? icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          colors: [color.withOpacity(0.16), color.withOpacity(0.06)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: color.withOpacity(0.26)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.10),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: color.withOpacity(0.16),
                border: Border.all(color: color.withOpacity(0.28)),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Colors.black54,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendChip(String text, Color c) {
    return Container(
      margin: const EdgeInsets.only(right: 8, bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: c.withOpacity(0.10),
        border: Border.all(color: c.withOpacity(0.20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: c,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _glassyCard({required Widget child}) {
    final card = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white.withOpacity(0.62)),
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.86),
            Colors.white.withOpacity(0.62),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 26,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: child,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Stack(
        children: [
          if (!_disableBlurInThisBuild)
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: const SizedBox.expand(),
              ),
            ),
          card,
        ],
      ),
    );
  }

  Widget _safePrimaryButton({
    required VoidCallback? onPressed,
    required Widget icon,
    required String label,
  }) {
    if (!_webDebugSafe) {
      return ElevatedButton.icon(
        onPressed: onPressed,
        icon: icon,
        label: Text(label),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      );
    }

    final enabled = onPressed != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onPressed : null,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.55,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: Theme.of(context).colorScheme.primary.withOpacity(0.14),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.28),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              const SizedBox(width: 10),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w900)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _safeSecondaryButton({
    required VoidCallback? onPressed,
    required IconData icon,
    required String label,
  }) {
    if (!_webDebugSafe) {
      return OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      );
    }

    final enabled = onPressed != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onPressed : null,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.55,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: Colors.white.withOpacity(0.55),
            border: Border.all(color: Colors.black12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon),
              const SizedBox(width: 10),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w900)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniInfo({
    required IconData icon,
    required Color color,
    required String title,
    required String body,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: color.withOpacity(0.08),
        border: Border.all(color: color.withOpacity(0.20)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: color.withOpacity(0.12),
              border: Border.all(color: color.withOpacity(0.22)),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: const TextStyle(
                    color: Colors.black87,
                    height: 1.4,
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

  Widget _helpTile({required String title, required Widget child}) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: Container(
        margin: const EdgeInsets.only(top: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: Colors.black.withOpacity(0.03),
          border: Border.all(color: Colors.black.withOpacity(0.08)),
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          collapsedShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          leading: const Icon(
            Icons.info_outline_rounded,
            color: Colors.black54,
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 13.5,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          children: [child],
        ),
      ),
    );
  }

  // ===================== build =====================
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final depP = widget.pack.depression.predictProbs(widget.economicX);
    final anxP = widget.pack.anxiety.predictProbs(widget.economicX);
    final strP = widget.pack.stress.predictProbs(widget.economicX);

    final depC = widget.pack.depression.predictClass(widget.economicX);
    final anxC = widget.pack.anxiety.predictClass(widget.economicX);
    final strC = widget.pack.stress.predictClass(widget.economicX);

    final depExp = _expected(depP);
    final anxExp = _expected(anxP);
    final strExp = _expected(strP);
    final avgRisk = (depExp + anxExp + strExp) / 3.0;

    final depScore = _sumByIdx(depresIdx);
    final anxScore = _sumByIdx(anxietyIdx);
    final strScore = _sumByIdx(stressIdx);

    final depCat = _catDep(depScore);
    final anxCat = _catAnx(anxScore);
    final strCat = _catStr(strScore);

    final depLvl = _level(depCat);
    final anxLvl = _level(anxCat);
    final strLvl = _level(strCat);
    final avgDass = (depLvl + anxLvl + strLvl) / 3.0;

    final finalScore = 0.70 * avgDass + 0.30 * avgRisk;
    final int finalLvl = finalScore.round().clamp(1, 5).toInt();
    final finalLabel = _finalLabel(finalLvl);
    final headline = _headlineSimple(finalLvl);
    final guidance = _guidanceSimple(finalLvl: finalLvl);

    const domainLabels = ["Depresi", "Kecemasan", "Stres"];
    final domainLvls = [depLvl, anxLvl, strLvl];
    final domainColors = domainLvls.map(_severityColor).toList();
    const domainValues = [1.0, 1.0, 1.0];

    final severityCounts = [0, 0, 0, 0, 0];
    severityCounts[depLvl - 1]++;
    severityCounts[anxLvl - 1]++;
    severityCounts[strLvl - 1]++;

    const severityLabels = [
      "Normal",
      "Ringan",
      "Sedang",
      "Berat",
      "Sangat Berat",
    ];
    final severityColors = List.generate(5, (i) => _severityColor(i + 1));

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Hasil Skrining Risiko"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _bgCtrl,
              builder: (_, __) {
                final t = _bgCtrl.value;
                return Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: const Alignment(-1, -1),
                      end: const Alignment(1, 1),
                      colors: [
                        cs.primary.withOpacity(0.10 + t * 0.06),
                        cs.secondary.withOpacity(0.08),
                        cs.surface,
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned(
            top: -90,
            right: -70,
            child: IgnorePointer(
              child: _Blob(
                size: 260,
                color: cs.primary.withOpacity(0.18),
                disableBlur: _disableBlurInThisBuild,
              ),
            ),
          ),
          Positioned(
            bottom: -120,
            left: -80,
            child: IgnorePointer(
              child: _Blob(
                size: 300,
                color: cs.secondary.withOpacity(0.14),
                disableBlur: _disableBlurInThisBuild,
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 980),
                child: NotificationListener<ScrollNotification>(
                  onNotification: (n) {
                    if (n is ScrollStartNotification) {
                      if (!_isScrolling) setState(() => _isScrolling = true);
                    } else if (n is ScrollEndNotification) {
                      if (_isScrolling) setState(() => _isScrolling = false);
                    }
                    return false;
                  },
                  child: CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate(
                            [
                              _pageHeader(userName: widget.userName),
                              const SizedBox(height: 12),

                              _glassyCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          width: 92,
                                          height: 92,
                                          child: MoodMascot(level: finalLvl),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                "Halo, $_displayUserName!",
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w900,
                                                  color: cs.primary.withOpacity(
                                                    0.95,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              const Text(
                                                "Kondisi kamu",
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w900,
                                                  color: Colors.black54,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                headline,
                                                style: const TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.w900,
                                                  letterSpacing: -0.4,
                                                ),
                                              ),
                                              const SizedBox(height: 10),
                                              Wrap(
                                                spacing: 10,
                                                runSpacing: 10,
                                                children: [
                                                  _pill(
                                                    text:
                                                        "Hasil utama: $finalLabel",
                                                    color: _severityColor(
                                                      finalLvl,
                                                    ),
                                                  ),
                                                  _pill(
                                                    text:
                                                        "Skor: ${finalScore.toStringAsFixed(2)}/5",
                                                    color: cs.primary,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    LayoutBuilder(
                                      builder: (_, c) {
                                        final w = c.maxWidth;
                                        const gap = 12.0;
                                        final isSmall = w < 420;
                                        final itemW =
                                            isSmall ? w : (w - gap) / 2;

                                        return Wrap(
                                          spacing: gap,
                                          runSpacing: 12,
                                          children: [
                                            SizedBox(
                                              width: itemW,
                                              child: _metricTile(
                                                label: "Tekanan ekonomi",
                                                value:
                                                    "${widget.economicX.toInt()}/5",
                                                color: cs.secondary,
                                                icon: Icons.trending_up_rounded,
                                              ),
                                            ),
                                            SizedBox(
                                              width: itemW,
                                              child: _metricTile(
                                                label: "Rata-rata DASS (level)",
                                                value: avgDass
                                                    .toStringAsFixed(2),
                                                color: _riskColor(avgDass),
                                                icon: Icons
                                                    .psychology_alt_rounded,
                                              ),
                                            ),
                                            SizedBox(
                                              width: itemW,
                                              child: _metricTile(
                                                label:
                                                    "Perkiraan risiko (model)",
                                                value: avgRisk
                                                    .toStringAsFixed(2),
                                                color: _riskColor(avgRisk),
                                                icon: Icons.functions_rounded,
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 10),
                                    Wrap(
                                      children: [
                                        _legendChip("Normal", _severityColor(1)),
                                        _legendChip("Ringan", _severityColor(2)),
                                        _legendChip("Sedang", _severityColor(3)),
                                        _legendChip("Berat", _severityColor(4)),
                                        _legendChip(
                                          "Sangat Berat",
                                          _severityColor(5),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      guidance,
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        height: 1.55,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      "Catatan: ini skrining/ringkasan risiko, bukan diagnosis klinis.",
                                      style: TextStyle(
                                        color: Colors.black54,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 14),

                              _glassyCard(
                                child: LayoutBuilder(
                                  builder: (context, c) {
                                    final isNarrow = c.maxWidth < 720;

                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _sectionTitle(
                                          Icons.insights_rounded,
                                          "Visual Ringkas",
                                          cs.primary,
                                        ),
                                        const SizedBox(height: 8),
                                        const Text(
                                          "Donat menunjukkan 3 domain DASS (Depresi, Kecemasan, Stres). "
                                          "Batang menunjukkan jumlah domain di tiap level (0–3).",
                                          style: TextStyle(
                                            color: Colors.black54,
                                            height: 1.45,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(height: 14),
                                        if (isNarrow) ...[
                                          SizedBox(
                                            height: 340,
                                            width: double.infinity,
                                            child: _DonutChart3D(
                                              size: 300,
                                              values: domainValues,
                                              colors: domainColors,
                                              centerTop: "Domain DASS",
                                              centerBottom: "3",
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          _DomainLegend(
                                            labels: domainLabels,
                                            lvls: domainLvls,
                                            colors: domainColors,
                                            cats: [depCat, anxCat, strCat],
                                            scores: [
                                              depScore,
                                              anxScore,
                                              strScore,
                                            ],
                                          ),
                                        ] else ...[
                                          Row(
                                            children: [
                                              Expanded(
                                                flex: 6,
                                                child: SizedBox(
                                                  height: 320,
                                                  child: _DonutChart3D(
                                                    size: 280,
                                                    values: domainValues,
                                                    colors: domainColors,
                                                    centerTop: "Domain DASS",
                                                    centerBottom: "3",
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                flex: 8,
                                                child: _DomainLegend(
                                                  labels: domainLabels,
                                                  lvls: domainLvls,
                                                  colors: domainColors,
                                                  cats: [
                                                    depCat,
                                                    anxCat,
                                                    strCat,
                                                  ],
                                                  scores: [
                                                    depScore,
                                                    anxScore,
                                                    strScore,
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                        const SizedBox(height: 14),
                                        const Divider(height: 1),
                                        const SizedBox(height: 14),
                                        _SeverityBars(
                                          labels: severityLabels,
                                          counts: severityCounts,
                                          colors: severityColors,
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),

                              const SizedBox(height: 14),

                              _glassyCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _sectionTitle(
                                      Icons.analytics_rounded,
                                      "Detail DASS-21 (Aktual)",
                                      cs.secondary,
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      "Bagian ini menampilkan skor dari jawaban kamu.",
                                      style: TextStyle(
                                        color: Colors.black54,
                                        height: 1.45,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    _ScoreBars(
                                      items: [
                                        _ScoreItem(
                                          name: "Depresi",
                                          score: depScore,
                                          cat: depCat,
                                          level: depLvl,
                                        ),
                                        _ScoreItem(
                                          name: "Kecemasan",
                                          score: anxScore,
                                          cat: anxCat,
                                          level: anxLvl,
                                        ),
                                        _ScoreItem(
                                          name: "Stres",
                                          score: strScore,
                                          cat: strCat,
                                          level: strLvl,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 14),

                              _glassyCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _sectionTitle(
                                      Icons.functions_rounded,
                                      "Perkiraan Risiko (Model)",
                                      cs.primary,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      _riskVeryShortNote(),
                                      style: const TextStyle(
                                        color: Colors.black54,
                                        height: 1.45,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                    _miniInfo(
                                      icon: Icons.auto_graph_rounded,
                                      color: _riskColor(avgRisk),
                                      title: "Hasil model",
                                      body:
                                          "${avgRisk.toStringAsFixed(2)}/5 → ${_riskShortLabel(avgRisk)}.\n${_riskOneLineMeaning(avgRisk)}",
                                    ),
                                    _helpTile(
                                      title: "Kenapa ada angka 1–5?",
                                      child: Text(
                                        "Model punya 5 level: 1=Normal ... 5=Sangat Berat.\n"
                                        "Nilai ${avgRisk.toStringAsFixed(2)} itu ringkasan dari peluang level-level itu.\n"
                                        "Jadi angka ini cuma untuk memudahkan baca: makin besar → makin tinggi kamu berisiko mengalaminya.",
                                        style: const TextStyle(
                                          color: Colors.black87,
                                          height: 1.45,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    LayoutBuilder(
                                      builder: (context, c) {
                                        final isNarrow = c.maxWidth < 520;
                                        if (!isNarrow) {
                                          return OLRSection(
                                            labels: widget.pack.labels,
                                            economicX: widget.economicX,
                                            depP: depP,
                                            anxP: anxP,
                                            strP: strP,
                                            depPred:
                                                widget.pack.labels[depC - 1],
                                            anxPred:
                                                widget.pack.labels[anxC - 1],
                                            strPred:
                                                widget.pack.labels[strC - 1],
                                            depExp: depExp,
                                            anxExp: anxExp,
                                            strExp: strExp,
                                          );
                                        }
                                        return SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          child: ConstrainedBox(
                                            constraints: const BoxConstraints(
                                              minWidth: 560,
                                            ),
                                            child: OLRSection(
                                              labels: widget.pack.labels,
                                              economicX: widget.economicX,
                                              depP: depP,
                                              anxP: anxP,
                                              strP: strP,
                                              depPred:
                                                  widget.pack.labels[depC - 1],
                                              anxPred:
                                                  widget.pack.labels[anxC - 1],
                                              strPred:
                                                  widget.pack.labels[strC - 1],
                                              depExp: depExp,
                                              anxExp: anxExp,
                                              strExp: strExp,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      "Catatan singkat: makin besar angka tekanan ekonomi, makin tinggi risikonya kamu bisa mengalami depresi, kecemasan, dan stres menurut model.",
                                      style: TextStyle(
                                        color: Colors.black.withOpacity(0.55),
                                        height: 1.45,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 14),

                              _glassyCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _sectionTitle(
                                      Icons.picture_as_pdf_rounded,
                                      "Unduh Laporan Analisis",
                                      cs.secondary,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      "Berikut laporan dari tes $_displayUserName ya!",
                                      style: const TextStyle(
                                        color: Colors.black54,
                                        height: 1.45,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    LayoutBuilder(
                                      builder: (_, c) {
                                        final w = c.maxWidth;
                                        final isSmall = w < 380;
                                        final btnW = isSmall ? w : null;

                                        return Wrap(
                                          spacing: 12,
                                          runSpacing: 12,
                                          children: [
                                            SizedBox(
                                              width: btnW,
                                              child: _safeSecondaryButton(
                                                onPressed: _isScrolling
                                                    ? null
                                                    : () => Navigator.pop(
                                                          context,
                                                        ),
                                                icon: Icons.arrow_back_rounded,
                                                label: "Kembali",
                                              ),
                                            ),
                                            SizedBox(
                                              width: btnW,
                                              child: _safePrimaryButton(
                                                onPressed:
                                                    (_saving || _isScrolling)
                                                        ? null
                                                        : () => _downloadPdf(
                                                              economicX: widget
                                                                  .economicX
                                                                  .toInt(),
                                                              depScore:
                                                                  depScore,
                                                              anxScore:
                                                                  anxScore,
                                                              strScore:
                                                                  strScore,
                                                              depCat: depCat,
                                                              anxCat: anxCat,
                                                              strCat: strCat,
                                                              finalScore:
                                                                  finalScore,
                                                              finalLabel:
                                                                  finalLabel,
                                                              avgDass:
                                                                  avgDass,
                                                              avgRisk:
                                                                  avgRisk,
                                                            ),
                                                icon: _saving
                                                    ? const SizedBox(
                                                        width: 18,
                                                        height: 18,
                                                        child:
                                                            CircularProgressIndicator(
                                                          strokeWidth: 2,
                                                        ),
                                                      )
                                                    : const Icon(
                                                        Icons.download_rounded,
                                                      ),
                                                label: _saving
                                                    ? "Menyimpan..."
                                                    : "Unduh PDF",
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 16),
                                    const Divider(height: 1),
                                    const SizedBox(height: 14),
                                    _sectionTitle(
                                      Icons.dataset_rounded,
                                      "Dataset (hasil input responden)",
                                      cs.primary,
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      "Kamu bisa export dataset CSV dari hasil input responden. "
                                      "Formatnya memuat created_at, full_name, TekananEkonomi, dan DASS_1 sampai DASS_21.",
                                      style: TextStyle(
                                        color: Colors.black54,
                                        height: 1.45,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    LayoutBuilder(
                                      builder: (_, c) {
                                        final w = c.maxWidth;
                                        final isSmall = w < 380;
                                        final btnW = isSmall ? w : null;

                                        return Wrap(
                                          spacing: 12,
                                          runSpacing: 12,
                                          children: [
                                            SizedBox(
                                              width: btnW,
                                              child: _safeSecondaryButton(
                                                onPressed:
                                                    (_exportingDataset ||
                                                            _isScrolling)
                                                        ? null
                                                        : _exportDatasetCsv,
                                                icon:
                                                    Icons.table_view_rounded,
                                                label: _exportingDataset
                                                    ? "Memproses..."
                                                    : "Export Dataset",
                                              ),
                                            ),
                                            SizedBox(
                                              width: btnW,
                                              child: _safeSecondaryButton(
                                                onPressed:
                                                    (_exportingDataset ||
                                                            _isScrolling)
                                                        ? null
                                                        : _shareDatasetCsv,
                                                icon: Icons.share_rounded,
                                                label: _exportingDataset
                                                    ? "Memproses..."
                                                    : "Share Dataset",
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 10),
                              const Center(
                                child: Text(
                                  "© 2026 • Firda Haliza • Dashboard Skrining",
                                  style: TextStyle(
                                    color: Colors.black45,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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

// ===================== Visual Components =====================

class _Blob extends StatelessWidget {
  final double size;
  final Color color;
  final bool disableBlur;

  const _Blob({
    required this.size,
    required this.color,
    required this.disableBlur,
  });

  @override
  Widget build(BuildContext context) {
    final core = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 30,
            offset: Offset(0, 18),
          ),
        ],
      ),
    );

    if (disableBlur) return core;

    return SizedBox(
      width: size,
      height: size,
      child: ClipOval(
        child: Stack(
          children: [
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                child: const SizedBox.expand(),
              ),
            ),
            core,
          ],
        ),
      ),
    );
  }
}

class _DonutChart3D extends StatelessWidget {
  final double size;
  final List<double> values;
  final List<Color> colors;
  final String centerTop;
  final String centerBottom;

  const _DonutChart3D({
    required this.size,
    required this.values,
    required this.colors,
    required this.centerTop,
    required this.centerBottom,
  });

  @override
  Widget build(BuildContext context) {
    final s = Size.square(size);

    return RepaintBoundary(
      child: Stack(
        alignment: Alignment.center,
        children: [
          IgnorePointer(
            child: Transform.translate(
              offset: const Offset(0, 8),
              child: CustomPaint(size: s, painter: _DonutShadowPainter()),
            ),
          ),
          IgnorePointer(
            child: CustomPaint(
              size: s,
              painter: _DonutPainter(values: values, colors: colors),
            ),
          ),
          IgnorePointer(
            child: CustomPaint(size: s, painter: _DonutHighlightPainter()),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              color: Colors.white.withOpacity(0.84),
              border: Border.all(color: Colors.white.withOpacity(0.90)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1A000000),
                  blurRadius: 16,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  centerTop,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  centerBottom,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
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

class _DonutShadowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide / 2) * 0.90;
    final stroke = radius * 0.30;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final shadow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = const Color(0x22000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14)
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, 0, 6.283185, false, shadow);
  }

  @override
  bool shouldRepaint(covariant _DonutShadowPainter oldDelegate) => false;
}

class _DonutHighlightPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide / 2) * 0.90;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final highlight = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = const Color(0x44FFFFFF)
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -2.0, 1.05, false, highlight);
  }

  @override
  bool shouldRepaint(covariant _DonutHighlightPainter oldDelegate) => false;
}

class _DonutPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;

  _DonutPainter({required this.values, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold<double>(0, (a, b) => a + b);
    if (total <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide / 2) * 0.90;
    final stroke = radius * 0.30;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final bg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = const Color(0x12000000)
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 6.283185, false, bg);

    double start = -1.570796;
    for (int i = 0; i < values.length; i++) {
      final sweep = (values[i] / total) * 6.283185;
      if (sweep <= 0) continue;

      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: [colors[i].withOpacity(1.0), Colors.white.withOpacity(0.25)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(rect)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.8);

      canvas.drawArc(rect, start, sweep, false, paint);
      start += sweep;
    }

    final inner = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0x22FFFFFF);
    canvas.drawCircle(center, radius - stroke / 2, inner);
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.colors != colors;
}

class _DomainLegend extends StatelessWidget {
  final List<String> labels;
  final List<int> lvls;
  final List<Color> colors;
  final List<String> cats;
  final List<int> scores;

  const _DomainLegend({
    required this.labels,
    required this.lvls,
    required this.colors,
    required this.cats,
    required this.scores,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(labels.length, (i) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              colors: [
                colors[i].withOpacity(0.12),
                colors[i].withOpacity(0.06),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: colors[i].withOpacity(0.26)),
          ),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: colors[i],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      labels[i],
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Skor: ${scores[i]} • Level: ${lvls[i]} • ${cats[i]}",
                      style: const TextStyle(
                        color: Colors.black54,
                        fontWeight: FontWeight.w600,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _SeverityBars extends StatelessWidget {
  final List<String> labels;
  final List<int> counts;
  final List<Color> colors;

  const _SeverityBars({
    required this.labels,
    required this.counts,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    const max = 3;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Batang Level (0–3 domain)",
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 10),
        ...List.generate(labels.length, (i) {
          final v = counts[i];
          final p = (v / max).clamp(0.0, 1.0);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                SizedBox(
                  width: 92,
                  child: Text(
                    labels[i],
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: p,
                      minHeight: 10,
                      backgroundColor: Colors.black12,
                      valueColor: AlwaysStoppedAnimation(colors[i]),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: colors[i].withOpacity(0.12),
                    border: Border.all(color: colors[i].withOpacity(0.24)),
                  ),
                  child: Text(
                    "$v",
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: colors[i],
                    ),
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

class _ScoreItem {
  final String name;
  final int score;
  final String cat;
  final int level;

  _ScoreItem({
    required this.name,
    required this.score,
    required this.cat,
    required this.level,
  });
}

class _ScoreBars extends StatelessWidget {
  final List<_ScoreItem> items;

  const _ScoreBars({required this.items});

  Color _lvlColor(int lvl) {
    switch (lvl) {
      case 1:
        return const Color(0xFF00DCA5);
      case 2:
        return const Color(0xFF2DD4BF);
      case 3:
        return const Color(0xFFFFD60A);
      case 4:
        return const Color(0xFFFF4D9D);
      default:
        return const Color(0xFFFF2D2D);
    }
  }

  @override
  Widget build(BuildContext context) {
    const maxScore = 42.0;

    return Column(
      children: items.map((it) {
        final c = _lvlColor(it.level);
        final p = (it.score / maxScore).clamp(0.0, 1.0);

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      it.name,
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                  Text(
                    "${it.score}",
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      color: c.withOpacity(0.12),
                      border: Border.all(color: c.withOpacity(0.24)),
                    ),
                    child: Text(
                      it.cat,
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: c,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: p,
                  minHeight: 10,
                  backgroundColor: Colors.black12,
                  valueColor: AlwaysStoppedAnimation(c),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}