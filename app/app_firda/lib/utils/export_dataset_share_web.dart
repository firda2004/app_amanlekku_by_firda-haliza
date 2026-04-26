// lib/utils/export_dataset_share_web.dart
import 'dart:convert';

import 'package:universal_html/html.dart' as html;

/// Web implementation.
/// Tidak ada path file. Kita trigger download ke laptop user.
Future<String?> exportCombinedCsvToLocal({
  required String csv,
  required String fileNamePrefix,
}) async {
  final ts = DateTime.now().millisecondsSinceEpoch;
  final fileName = '${fileNamePrefix}_$ts.csv';

  final bytes = utf8.encode(csv);
  final blob = html.Blob([bytes], 'text/csv;charset=utf-8');
  final url = html.Url.createObjectUrlFromBlob(blob);

  final a = html.AnchorElement(href: url)
    ..download = fileName
    ..style.display = 'none';

  html.document.body!.children.add(a);
  a.click();
  a.remove();

  html.Url.revokeObjectUrl(url);
  return fileName;
}

/// Share di web fallback ke download.
Future<String?> shareCombinedCsv({
  required String csv,
  required String fileNamePrefix,
}) async {
  return exportCombinedCsvToLocal(
    csv: csv,
    fileNamePrefix: fileNamePrefix,
  );
}