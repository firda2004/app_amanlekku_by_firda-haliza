import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:media_store_plus/media_store_plus.dart';
import 'package:path_provider/path_provider.dart';

final MediaStore _ms = MediaStore();

Future<String?> savePdfBytes({
  required Uint8List bytes,
  required String fileName,
}) async {
  try {
    final safe = fileName.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    final finalName = safe.toLowerCase().endsWith('.pdf') ? safe : '$safe.pdf';

    if (Platform.isAndroid) {
      final tmpDir = await getApplicationSupportDirectory();
      final tmpFile = File('${tmpDir.path}/$finalName');
      await tmpFile.writeAsBytes(bytes, flush: true);

      final info = await _ms.saveFile(
        tempFilePath: tmpFile.path,
        dirType: DirType.download,
        dirName: DirType.download.defaults,
      );

      debugPrint('MediaStore save PDF info: $info');

      // ✅ return string yang pasti (tanpa akses field info.*)
      return 'Download/$finalName';
    }

    final doc = await getApplicationDocumentsDirectory();
    final out = File('${doc.path}/$finalName');
    await out.writeAsBytes(bytes, flush: true);
    return out.path;
  } catch (e, st) {
    debugPrint('savePdfBytes error: $e');
    debugPrintStack(stackTrace: st);
    rethrow;
  }
}