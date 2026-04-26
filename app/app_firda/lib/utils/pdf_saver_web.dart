// lib/utils/pdf_saver_web.dart
import 'dart:async';
import 'dart:typed_data';
import 'dart:html' as html;

Future<String?> savePdfBytes({
  required Uint8List bytes,
  required String fileName,
}) async {
  // Pastikan type PDF benar
  final blob = html.Blob([bytes], 'application/pdf');
  final url = html.Url.createObjectUrlFromBlob(blob);

  final a = html.AnchorElement(href: url)
    ..download = fileName
    ..style.display = 'none'
    ..rel = 'noopener';

  // Edge kadang butuh element beneran ada di DOM
  html.document.body?.append(a);

  // click harus sync dari handler user gesture (tombol), jadi cukup langsung
  a.click();

  a.remove();

  // ✅ PENTING: jangan revoke langsung (Edge suka batal)
  Timer(const Duration(milliseconds: 500), () {
    html.Url.revokeObjectUrl(url);
  });

  return fileName;
}