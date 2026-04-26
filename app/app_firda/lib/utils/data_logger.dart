import 'dart:io' as io; // non-web

import 'package:csv/csv.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:universal_html/html.dart' as html;

class DataLogger {
  static const _fileName = 'dataset_actor_only.csv';
  static const _webKey = 'APP_FIRDA_dataset_actor_only_csv';

  static final ListToCsvConverter _csv = const ListToCsvConverter();

  static List<String> header() => [
        'created_at',
        'full_name',
        'TekananEkonomi',
        ...List.generate(21, (i) => 'DASS_${i + 1}'),
      ];

  static String _rowCsv(List<dynamic> row) => _csv.convert([row]);

  // =========================
  // WEB
  // =========================

  static Future<void> _webEnsureInitialized() async {
    final existing = html.window.localStorage[_webKey];
    if (existing != null && existing.trim().isNotEmpty) return;

    final headerLine = _rowCsv(header());
    html.window.localStorage[_webKey] = '$headerLine\n';
  }

  static Future<void> _webAppendRow(List<dynamic> row) async {
    await _webEnsureInitialized();
    final rowLine = _rowCsv(row);
    final existing = html.window.localStorage[_webKey] ?? '';
    html.window.localStorage[_webKey] =
        '${existing.trimRight()}\n$rowLine\n';
  }

  static Future<String?> _webReadAll() async {
    await _webEnsureInitialized();
    return html.window.localStorage[_webKey];
  }

  static Future<void> _webClear() async {
    html.window.localStorage.remove(_webKey);
  }

  // =========================
  // FILE
  // =========================

  static Future<io.Directory> _docDir() async =>
      getApplicationDocumentsDirectory();

  static Future<io.File> _file() async {
    final dir = await _docDir();
    return io.File('${dir.path}/$_fileName');
  }

  static Future<void> _fileEnsureInitialized() async {
    final file = await _file();
    final exists = await file.exists();
    if (exists) return;

    final headerLine = _rowCsv(header());
    await file.writeAsString('$headerLine\n');
  }

  static Future<void> _fileAppendRow(List<dynamic> row) async {
    await _fileEnsureInitialized();

    final file = await _file();
    final rowLine = _rowCsv(row);
    await file.writeAsString('$rowLine\n', mode: io.FileMode.append);
  }

  static Future<String?> _fileReadAll() async {
    await _fileEnsureInitialized();
    final file = await _file();
    if (!await file.exists()) return null;
    return file.readAsString();
  }

  static Future<void> _fileClear() async {
    final file = await _file();
    if (await file.exists()) {
      await file.delete();
    }
  }

  // =========================
  // PUBLIC API
  // =========================

  static Future<void> append({
    required String fullName,
    required int economicX,
    required List<int> dassAnswers,
  }) async {
    final row = [
      DateTime.now().toIso8601String(),
      fullName.trim(),
      economicX,
      ...dassAnswers,
    ];

    if (kIsWeb) {
      await _webAppendRow(row);
    } else {
      await _fileAppendRow(row);
    }
  }

  static Future<String?> readCombinedAsString() async {
    if (kIsWeb) return _webReadAll();
    return _fileReadAll();
  }

  static Future<void> clearCombined() async {
    if (kIsWeb) return _webClear();
    return _fileClear();
  }

  static Future<String?> combinedFilePath() async {
    if (kIsWeb) return null;
    final file = await _file();
    await _fileEnsureInitialized();
    return file.path;
  }
}