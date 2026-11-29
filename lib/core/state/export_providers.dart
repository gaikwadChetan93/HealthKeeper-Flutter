import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../auth/auth_controller.dart';

/// A download of your data, built on the server (GET /v1/me/exports).
class DataExport {
  final String id;
  final String? memberId;

  /// processing | ready | failed | expired
  final String status;
  final int? sizeBytes;
  final DateTime createdAt;
  final DateTime? expiresAt;

  const DataExport({
    required this.id,
    required this.memberId,
    required this.status,
    required this.sizeBytes,
    required this.createdAt,
    required this.expiresAt,
  });

  bool get isProcessing => status == 'processing';
  bool get isReady => status == 'ready';

  factory DataExport.fromJson(Map<String, dynamic> j) => DataExport(
        id: j['id'] as String,
        memberId: j['member_id'] as String?,
        status: j['status'] as String,
        sizeBytes: j['size_bytes'] as int?,
        createdAt: DateTime.parse(j['created_at'] as String).toLocal(),
        expiresAt: j['expires_at'] == null
            ? null
            : DateTime.parse(j['expires_at'] as String).toLocal(),
      );
}

/// The latest export, if any.
final latestExportProvider =
    FutureProvider.autoDispose<DataExport?>((ref) async {
  final data = await ref.read(apiClientProvider).get('/v1/me/exports')
      as Map<String, dynamic>;
  final items = data['items'] as List;
  return items.isEmpty
      ? null
      : DataExport.fromJson(items.first as Map<String, dynamic>);
});

final exportActionsProvider = Provider((ref) => ExportActions(ref));

class ExportActions {
  final Ref _ref;
  const ExportActions(this._ref);

  /// Starts building an export of everything (or of one family member).
  Future<DataExport> request({String? memberId}) async {
    final data = await _ref.read(apiClientProvider).post('/v1/me/exports',
        body: {if (memberId != null) 'member_id': memberId});
    _ref.invalidate(latestExportProvider);
    return DataExport.fromJson(data as Map<String, dynamic>);
  }

  /// Downloads the ZIP into the app's temporary folder, ready to share or save.
  /// The phone clears that folder; nothing is kept in the app's own storage.
  Future<File> download(DataExport export) async {
    final bytes = await _ref
        .read(apiClientProvider)
        .getBytes('/v1/me/exports/${export.id}/download');
    final dir = await getTemporaryDirectory();
    final d = export.createdAt;
    final name =
        'health-keeper-export-${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}.zip';
    final file = File('${dir.path}/$name');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }
}
