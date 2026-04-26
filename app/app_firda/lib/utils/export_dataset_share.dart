// lib/utils/export_dataset_share.dart
import '../utils/data_logger.dart';

// conditional import: web vs io
import 'export_dataset_share_io.dart'
    if (dart.library.html) 'export_dataset_share_web.dart' as impl;

/// API tunggal untuk semua platform:
/// - Web: download file .csv
/// - Android/iOS/Desktop: simpan file lokal + (opsional) share
class ExportDatasetShare {
  /// Export dataset actor-only ke "local" user:
  /// - Web: download (return fileName)
  /// - Non-web: simpan ke Documents/Temporary (return path)
  static Future<String?> exportCombinedCsvToLocal({
    String? fileNamePrefix,
  }) async {
    final csv = await DataLogger.readCombinedAsString();
    if (csv == null || csv.trim().isEmpty) return null;

    return impl.exportCombinedCsvToLocal(
      csv: csv,
      fileNamePrefix: fileNamePrefix ?? 'dataset_actor_only',
    );
  }

  /// Share dataset actor-only:
  /// - Web: fallback ke download (return fileName)
  /// - Android/iOS/Desktop: share via share_plus (return path / fileName)
  static Future<String?> shareCombinedCsv({
    String? fileNamePrefix,
  }) async {
    final csv = await DataLogger.readCombinedAsString();
    if (csv == null || csv.trim().isEmpty) return null;

    return impl.shareCombinedCsv(
      csv: csv,
      fileNamePrefix: fileNamePrefix ?? 'dataset_actor_only',
    );
  }
}