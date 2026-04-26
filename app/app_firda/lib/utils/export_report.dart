import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class ExportReport {
  static Future<Uint8List> buildPdfBytes({
    required String watermarkText,
    required String userName,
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
    final interR = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Inter-Regular.ttf'),
    );
    final interSB = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Inter-SemiBold.ttf'),
    );
    final interB = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Inter-Bold.ttf'),
    );

    final doc = pw.Document(
      title: 'Laporan Hasil Analisis',
      author: 'Dashboard Skrining',
      creator: 'App Firda',
      subject: 'Laporan Skrining',
    );

    final dateText = _dateIndoLong(DateTime.now());
    final finalLvl = _levelFromCat(finalLabel);
    final safeUserName = userName.trim().isEmpty ? 'Mahasiswa' : userName.trim();

    final wm = _composeWatermark(watermarkText);

    const double headerAreaH = 110;

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(28, 18, 28, 20),
        build: (ctx) {
          final pageW = ctx.page.pageFormat.availableWidth;
          final pageH = ctx.page.pageFormat.availableHeight;

          return pw.Stack(
            children: [
              // ================= BG ala UI =================
              pw.Positioned.fill(
                child: _bgUx(pageW, pageH),
              ),

              // ================= DATE kanan atas =================
              pw.Positioned(
                top: 4,
                right: 4,
                child: pw.Text(
                  dateText,
                  style: pw.TextStyle(
                    font: interSB,
                    fontSize: 10.0,
                    color: PdfColors.grey,
                  ),
                ),
              ),

              // ================= TITLE CARD tengah =================
              pw.Positioned(
                top: 20,
                left: 0,
                right: 0,
                child: pw.Center(
                  child: pw.Container(
                    width: 410,
                    padding: const pw.EdgeInsets.fromLTRB(18, 14, 18, 12),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.white,
                      borderRadius: pw.BorderRadius.circular(18),
                      border: pw.Border.all(color: PdfColors.grey300),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.center,
                      children: [
                        pw.Text(
                          'LAPORAN HASIL ANALISIS',
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(
                            font: interB,
                            fontSize: 18.6,
                            letterSpacing: 0.6,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          'APLIKASI SKRINING DEPRESI, KECEMASAN, DAN STRES',
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(font: interSB, fontSize: 10.0),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          'BERDASARKAN TEKANAN EKONOMI',
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(font: interSB, fontSize: 10.0),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ================= CONTENT =================
              pw.Positioned.fill(
                child: pw.Padding(
                  padding: const pw.EdgeInsets.only(top: headerAreaH),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                    children: [
                      // ===== IDENTITAS SINGKAT =====
                      pw.Container(
                        padding: const pw.EdgeInsets.fromLTRB(14, 10, 14, 10),
                        decoration: pw.BoxDecoration(
                          color: PdfColors.white,
                          borderRadius: pw.BorderRadius.circular(16),
                          border: pw.Border.all(color: PdfColors.grey300),
                        ),
                        child: pw.Row(
                          children: [
                            pw.Expanded(
                              child: pw.RichText(
                                text: pw.TextSpan(
                                  style: pw.TextStyle(
                                    font: interSB,
                                    fontSize: 10.6,
                                    color: PdfColors.grey800,
                                  ),
                                  children: [
                                    const pw.TextSpan(text: 'Nama Lengkap: '),
                                    pw.TextSpan(
                                      text: safeUserName,
                                      style: pw.TextStyle(
                                        font: interB,
                                        color: PdfColors.deepPurple,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            pw.SizedBox(width: 12),
                            pw.RichText(
                              text: pw.TextSpan(
                                style: pw.TextStyle(
                                  font: interSB,
                                  fontSize: 10.4,
                                  color: PdfColors.grey800,
                                ),
                                children: [
                                  const pw.TextSpan(text: 'Tekanan ekonomi: '),
                                  pw.TextSpan(
                                    text: '$economicX/5',
                                    style: pw.TextStyle(
                                      font: interB,
                                      color: PdfColors.deepPurple,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      pw.SizedBox(height: 10),

                      // ===== IKHTISAR =====
                      pw.Container(
                        padding: const pw.EdgeInsets.fromLTRB(14, 12, 14, 12),
                        decoration: pw.BoxDecoration(
                          color: PdfColors.white,
                          borderRadius: pw.BorderRadius.circular(16),
                          border: pw.Border.all(color: PdfColors.grey300),
                        ),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                          children: [
                            pw.Row(
                              children: [
                                pw.Spacer(),
                                pw.Container(
                                  padding: const pw.EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: pw.BoxDecoration(
                                    color: _blendToWhite(
                                      _pdfColorFromValue(finalScore),
                                      0.82,
                                    ),
                                    borderRadius: pw.BorderRadius.circular(10),
                                    border: pw.Border.all(
                                      color: _blendToWhite(
                                        _pdfColorFromValue(finalScore),
                                        0.55,
                                      ),
                                      width: 1,
                                    ),
                                  ),
                                  child: pw.RichText(
                                    text: pw.TextSpan(
                                      children: [
                                        pw.TextSpan(
                                          text: 'Hasil utama: ',
                                          style: pw.TextStyle(
                                            font: interSB,
                                            fontSize: 12.0,
                                            color: PdfColors.black,
                                          ),
                                        ),
                                        pw.TextSpan(
                                          text: finalLabel,
                                          style: pw.TextStyle(
                                            font: interB,
                                            fontSize: 12.0,
                                            color: PdfColors.black,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                pw.Spacer(),
                              ],
                            ),
                            pw.SizedBox(height: 10),
                            pw.Text(
                              'Arah tindak lanjut',
                              style: pw.TextStyle(
                                font: interB,
                                fontSize: 11.8,
                              ),
                            ),
                            pw.SizedBox(height: 4),
                            pw.Text(
                              _guidanceReport(finalLvl),
                              style: pw.TextStyle(
                                font: interR,
                                fontSize: 10.2,
                                height: 1.25,
                              ),
                            ),
                            pw.SizedBox(height: 8),
                            _coreConclusion(
                              finalLvl,
                              finalLabel,
                              interR,
                              interB,
                            ),
                          ],
                        ),
                      ),

                      pw.SizedBox(height: 10),

                      // ===== DASS TABLE =====
                      _cardUx(
                        title: 'Skor DASS-21 (Jawaban)',
                        accent: PdfColors.teal,
                        interSB: interSB,
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              'Tabel ini merangkum skor berdasarkan jawaban yang kamu isi.',
                              style: pw.TextStyle(font: interR, fontSize: 10.2),
                            ),
                            pw.SizedBox(height: 8),
                            _tableDassUx(
                              rows: [
                                _DassRow('Depresi', depScore, depCat),
                                _DassRow('Kecemasan', anxScore, anxCat),
                                _DassRow('Stres', strScore, strCat),
                              ],
                              interR: interR,
                              interSB: interSB,
                            ),
                            pw.SizedBox(height: 6),
                            pw.Text(
                              'Makna angka (level 1–5): 1 = Normal, 2 = Ringan, 3 = Sedang, 4 = Berat, 5 = Sangat Berat.',
                              style: pw.TextStyle(
                                font: interR,
                                fontSize: 9.3,
                                color: PdfColors.grey700,
                                height: 1.15,
                              ),
                            ),
                            pw.SizedBox(height: 3),
                            pw.Text(
                              'Catatan: kategori Normal sampai Sangat Berat adalah hasil pengelompokan skor DASS-21.',
                              style: pw.TextStyle(
                                font: interR,
                                fontSize: 9.2,
                                color: PdfColors.grey700,
                                height: 1.15,
                              ),
                            ),
                          ],
                        ),
                      ),

                      pw.SizedBox(height: 10),

                      // ===== MODEL RISK =====
                      _cardUx(
                        title: 'Perkiraan Model (Konteks Ekonomi)',
                        accent: PdfColors.blueGrey,
                        interSB: interSB,
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              'Bagian ini adalah perkiraan dari model Ordinal Logistic Regression berbasis tekanan ekonomi (bukan tes klinis). '
                              'Angka lebih besar artinya model menilai risiko kamu depresi, kecemasan, dan stres itu lebih tinggi.',
                              style: pw.TextStyle(
                                font: interR,
                                fontSize: 10.2,
                                height: 1.22,
                              ),
                            ),
                            pw.SizedBox(height: 8),
                            pw.Row(
                              children: [
                                pw.Expanded(
                                  child: _miniStatUx(
                                    title: 'Rata-rata DASS',
                                    value: avgDass.toStringAsFixed(2),
                                    tint: _pdfColorFromValue(avgDass),
                                    interSB: interSB,
                                    interB: interB,
                                  ),
                                ),
                                pw.SizedBox(width: 12),
                                pw.Expanded(
                                  child: _miniStatUx(
                                    title: 'Risiko (model)',
                                    value: avgRisk.toStringAsFixed(2),
                                    tint: _pdfColorFromValue(avgRisk),
                                    interSB: interSB,
                                    interB: interB,
                                  ),
                                ),
                                pw.SizedBox(width: 12),
                                pw.Expanded(
                                  child: _miniStatUx(
                                    title: 'Skor akhir',
                                    value: finalScore.toStringAsFixed(2),
                                    tint: _pdfColorFromValue(finalScore),
                                    interSB: interSB,
                                    interB: interB,
                                  ),
                                ),
                              ],
                            ),
                            pw.SizedBox(height: 6),
                            pw.Text(
                              'Interpretasi cepat (dibulatkan ke level 1–5): 1 = Normal, 2 = Ringan, 3 = Sedang, 4 = Berat, 5 = Sangat Berat.',
                              style: pw.TextStyle(
                                font: interR,
                                fontSize: 9.3,
                                color: PdfColors.grey700,
                                height: 1.15,
                              ),
                            ),
                            pw.SizedBox(height: 2),
                            pw.Text(
                              'Contoh: jika nilai mendekati 3 berarti kecenderungan level “Sedang”; mendekati 4 berarti “Berat”.',
                              style: pw.TextStyle(
                                font: interR,
                                fontSize: 9.2,
                                color: PdfColors.grey700,
                                height: 1.15,
                              ),
                            ),
                          ],
                        ),
                      ),

                      pw.SizedBox(height: 10),

                      // ===== CATATAN PENTING =====
                      _cardUx(
                        title: 'Catatan Penting',
                        accent: PdfColors.orange,
                        interSB: interSB,
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            _bullet(
                              '- Dokumen ini adalah skrining/ringkasan risiko, bukan diagnosis klinis.',
                              interR,
                            ),
                            _bullet(
                              '- Jika kamu merasa kewalahan, pertimbangkan konselor kampus/psikolog.',
                              interR,
                            ),
                            _bullet(
                              '- Jika ada pikiran menyakiti diri, segera hubungi bantuan darurat atau orang terdekat.',
                              interR,
                            ),
                          ],
                        ),
                      ),

                      pw.Spacer(),

                      // ===== FOOTER =====
                      pw.Container(
                        padding: const pw.EdgeInsets.only(top: 8),
                        child: pw.Row(
                          mainAxisAlignment:
                              pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Expanded(
                              child: pw.Text(
                                wm,
                                maxLines: 1,
                                overflow: pw.TextOverflow.clip,
                                style: pw.TextStyle(
                                  font: interR,
                                  fontSize: 6.6,
                                  color: PdfColors.grey600,
                                ),
                              ),
                            ),
                            pw.Text(
                              'Hal 1 / 1',
                              style: pw.TextStyle(
                                font: interR,
                                fontSize: 6.6,
                                color: PdfColors.grey600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  static String _composeWatermark(String watermarkText) {
    const base = 'Skripsi Firda Haliza-UMSU 2026';
    final wt = watermarkText.trim();
    if (wt.isEmpty) return base;
    if (wt.contains(base)) return wt;
    return '$base • $wt';
  }

  static pw.Widget _bgUx(double w, double h) {
    final base = PdfColor.fromInt(0xFFF1EEF9);
    final grid = PdfColor.fromInt(0xFFD9D3F0);

    final gridColor = _tint(grid, 0.55);

    final xs = <double>[0.33, 0.66];
    final ys = <double>[0.34, 0.66];

    return pw.Stack(
      children: [
        pw.Positioned.fill(
          child: pw.Container(color: base),
        ),

        ...xs.map((x) {
          final left = w * x;
          return pw.Positioned(
            left: left,
            top: 0,
            bottom: 0,
            child: pw.Container(width: 1.0, color: gridColor),
          );
        }),

        ...ys.map((y) {
          final top = h * y;
          return pw.Positioned(
            left: 0,
            right: 0,
            top: top,
            child: pw.Container(height: 1.0, color: gridColor),
          );
        }),

        pw.Positioned(
          bottom: -60,
          left: -40,
          child: pw.Container(
            width: 220,
            height: 220,
            decoration: pw.BoxDecoration(
              color: _tint(PdfColors.pink, 0.90),
              borderRadius: pw.BorderRadius.circular(26),
              border: pw.Border.all(color: _tint(PdfColors.pink, 0.84)),
            ),
          ),
        ),
        pw.Positioned(
          bottom: -70,
          left: 170,
          child: pw.Container(
            width: 260,
            height: 260,
            decoration: pw.BoxDecoration(
              color: _tint(PdfColors.indigo, 0.92),
              borderRadius: pw.BorderRadius.circular(30),
              border: pw.Border.all(color: _tint(PdfColors.indigo, 0.86)),
            ),
          ),
        ),
        pw.Positioned(
          bottom: -70,
          right: -60,
          child: pw.Container(
            width: 260,
            height: 260,
            decoration: pw.BoxDecoration(
              color: _tint(PdfColors.grey, 0.93),
              borderRadius: pw.BorderRadius.circular(30),
              border: pw.Border.all(color: _tint(PdfColors.grey, 0.88)),
            ),
          ),
        ),
      ],
    );
  }

  static PdfColor _tint(PdfColor c, double amountToWhite) =>
      _blendToWhite(c, amountToWhite.clamp(0.0, 1.0));

  static pw.Widget _cardUx({
    required String title,
    required PdfColor accent,
    required pw.Font interSB,
    required pw.Widget child,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.circular(16),
        border: pw.Border.all(color: PdfColors.grey300),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            children: [
              pw.Container(
                width: 10,
                height: 10,
                decoration: pw.BoxDecoration(
                  color: accent,
                  borderRadius: pw.BorderRadius.circular(3),
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(
                child: pw.Text(
                  title,
                  style: pw.TextStyle(font: interSB, fontSize: 12.0),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  static pw.Widget _miniStatUx({
    required String title,
    required String value,
    required PdfColor tint,
    required pw.Font interSB,
    required pw.Font interB,
  }) {
    final bg = _blendToWhite(tint, 0.86);
    final border = _blendToWhite(tint, 0.72);

    return pw.Container(
      padding: const pw.EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: pw.BoxDecoration(
        color: bg,
        borderRadius: pw.BorderRadius.circular(14),
        border: pw.Border.all(color: border),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              font: interSB,
              fontSize: 9.3,
              color: PdfColors.grey700,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            value,
            style: pw.TextStyle(font: interB, fontSize: 16.0, color: tint),
          ),
        ],
      ),
    );
  }

  static pw.Widget _bullet(String text, pw.Font interR) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Text(
        text,
        style: pw.TextStyle(font: interR, fontSize: 10.2, height: 1.25),
      ),
    );
  }

  static pw.Widget _tableDassUx({
    required List<_DassRow> rows,
    required pw.Font interR,
    required pw.Font interSB,
  }) {
    pw.Widget head(String t) => pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          child: pw.Text(t, style: pw.TextStyle(font: interSB, fontSize: 9.8)),
        );

    pw.Widget cell(String t, {pw.TextAlign align = pw.TextAlign.left}) =>
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          child: pw.Text(
            t,
            style: pw.TextStyle(font: interR, fontSize: 10.2),
            textAlign: align,
          ),
        );

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300),
      columnWidths: {
        0: const pw.FlexColumnWidth(1.6),
        1: const pw.FlexColumnWidth(0.6),
        2: const pw.FlexColumnWidth(1.2),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: [
            head('Domain'),
            head('Skor'),
            head('Kategori'),
          ],
        ),
        ...rows.map((r) {
          return pw.TableRow(
            children: [
              cell(r.domain),
              cell(r.score.toString(), align: pw.TextAlign.center),
              cell(r.category),
            ],
          );
        }),
      ],
    );
  }

  static pw.Widget _coreConclusion(
    int lvl,
    String finalLabel,
    pw.Font interR,
    pw.Font interB,
  ) {
    String core;
    if (lvl <= 2) {
      core = 'Masih aman';
    } else if (lvl == 3) {
      core = 'Sedang';
    } else {
      core = 'Perlu perhatian';
    }

    return pw.RichText(
      text: pw.TextSpan(
        style: pw.TextStyle(
          font: interR,
          fontSize: 10.2,
          color: PdfColors.grey800,
          height: 1.2,
        ),
        children: [
          const pw.TextSpan(text: 'Kesimpulan keadaanmu: '),
          pw.TextSpan(
            text: core,
            style: pw.TextStyle(font: interB),
          ),
          pw.TextSpan(text: ' (kategori: $finalLabel)'),
        ],
      ),
    );
  }

  static String _guidanceReport(int lvl) {
    if (lvl >= 5) {
      return 'Prioritaskan bantuan profesional. Jika kamu kewalahan, hubungi konselor kampus/psikolog. '
          'Kalau belum siap, mulai dari cerita ke orang yang kamu percaya.';
    }
    if (lvl == 4) {
      return 'Kurangi beban yang bisa dikurangi (tugas, jadwal, pengeluaran) dan minta dukungan orang terdekat. '
          'Jika berlanjut, pertimbangkan konselor kampus/psikolog.';
    }
    if (lvl == 3) {
      return 'Fokus ke 3 hal dasar: tidur cukup, makan teratur, dan gerak ringan 10–15 menit. '
          'Kurangi pemicu stres yang bisa kamu kontrol.';
    }
    return 'Pertahankan kebiasaan sehat: tidur cukup, makan teratur, dan jeda istirahat. '
        'Jika mulai mengganggu, pertimbangkan cek ulang secara berkala.';
  }

  static int _levelFromCat(String cat) {
    switch (cat.trim()) {
      case 'Normal':
        return 1;
      case 'Ringan':
        return 2;
      case 'Sedang':
        return 3;
      case 'Berat':
        return 4;
      case 'Sangat Berat':
        return 5;
      default:
        return 5;
    }
  }

  static PdfColor _pdfColorFromValue(double v) {
    if (v <= 2.0) return PdfColors.teal;
    if (v <= 3.2) return PdfColors.amber;
    return PdfColors.red;
  }

  static PdfColor _blendToWhite(PdfColor c, double strength) {
    final s = strength.clamp(0.0, 1.0);
    final r = (c.red * (1 - s) + 1.0 * s);
    final g = (c.green * (1 - s) + 1.0 * s);
    final b = (c.blue * (1 - s) + 1.0 * s);
    return PdfColor(r, g, b);
  }

  static String _dateIndoLong(DateTime d) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}

class _DassRow {
  final String domain;
  final int score;
  final String category;

  _DassRow(this.domain, this.score, this.category);
}