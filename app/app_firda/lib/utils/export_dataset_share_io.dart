// lib/utils/export_dataset_share_io.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:media_store_plus/media_store_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

final MediaStore _ms = MediaStore();

Future<String?> exportCombinedCsvToLocal({
  required String csv,
  required String fileNamePrefix,
}) async {
  try {
    final ts = DateTime.now().millisecondsSinceEpoch;
    final fileName = '${fileNamePrefix}_$ts.csv';

    if (Platform.isAndroid) {
      final tmpDir = await getApplicationSupportDirectory();
      final tmpFile = File('${tmpDir.path}/$fileName');
      await tmpFile.writeAsString(csv, encoding: utf8, flush: true);

      final info = await _ms.saveFile(
        tempFilePath: tmpFile.path,
        dirType: DirType.download,
        dirName: DirType.download.defaults,
      );

      debugPrint('MediaStore save CSV info: $info');

      return 'Download/$fileName';
    }

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(csv, encoding: utf8, flush: true);
    return file.path;
  } catch (e, st) {
    debugPrint('exportCombinedCsvToLocal error: $e');
    debugPrintStack(stackTrace: st);
    rethrow;
  }
}

Future<String?> shareCombinedCsv({
  required String csv,
  required String fileNamePrefix,
}) async {
  try {
    final ts = DateTime.now().millisecondsSinceEpoch;
    final fileName = '${fileNamePrefix}_$ts.csv';

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(csv, encoding: utf8, flush: true);

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Dataset hasil input responden',
    );

    return file.path;
  } catch (e, st) {
    debugPrint('shareCombinedCsv error: $e');
    debugPrintStack(stackTrace: st);
    rethrow;
  }
}