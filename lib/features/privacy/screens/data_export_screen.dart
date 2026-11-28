import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/theme/app_dimens.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/state/export_providers.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../../core/widgets/standard_app_header.dart';

/// Download a copy of everything: a ZIP with a readable summary, the complete data in a
/// machine-readable file, and the report files you uploaded. Built on the server, kept for
/// 7 days, one a day.
class DataExportScreen extends ConsumerStatefulWidget {
  const DataExportScreen({super.key});

  @override
  ConsumerState<DataExportScreen> createState() => _DataExportScreenState();
}

class _DataExportScreenState extends ConsumerState<DataExportScreen> {
  Timer? _poll;
  bool _busy = false;
  String? _error;

  static const _included = [
    (
      Icons.description_outlined,
      'A readable summary you can open in any browser'
    ),
    (Icons.data_object, 'All your data in a machine-readable file (JSON)'),
    (
      Icons.people_outline,
      'Every family member, record, lab report and doctor'
    ),
    (Icons.picture_as_pdf_outlined, 'The report files and photos you uploaded'),
  ];

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  /// While an export is being built, check every few seconds.
  void _watch(DataExport? export) {
    final processing = export?.isProcessing ?? false;
    if (processing && _poll == null) {
      _poll = Timer.periodic(const Duration(seconds: 2),
          (_) => ref.invalidate(latestExportProvider));
    } else if (!processing) {
      _poll?.cancel();
      _poll = null;
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _share(DataExport export) => _run(() async {
        final file = await ref.read(exportActionsProvider).download(export);
        await SharePlus.instance.share(ShareParams(
          files: [XFile(file.path, mimeType: 'application/zip')],
          subject: 'Health Keeper data export',
        ));
      });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final latest = ref.watch(latestExportProvider);
    _watch(latest.valueOrNull);

    return Scaffold(
      body: Column(children: [
        StandardAppHeader(title: 'Export My Data', onBack: () => context.pop()),
        Expanded(
          child: latest.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => LoadErrorView(
                error: e, onRetry: () => ref.invalidate(latestExportProvider)),
            data: (export) => ListView(
              padding: const EdgeInsets.all(AppDimens.spacingXL),
              children: [
                Icon(Icons.download_for_offline_outlined,
                    size: 64, color: theme.colorScheme.primary),
                const SizedBox(height: AppDimens.spacingL),
                Text('A copy of your data',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: AppDimens.spacingS),
                Text(
                  'Download everything Health Keeper holds for you and your family, '
                  'to keep or to take to another service.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: AppDimens.spacingXL),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimens.spacingL),
                    child: Column(children: [
                      for (final (icon, label) in _included)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(children: [
                            Icon(icon,
                                size: 20, color: theme.colorScheme.primary),
                            const SizedBox(width: AppDimens.spacingM),
                            Expanded(child: Text(label)),
                          ]),
                        ),
                    ]),
                  ),
                ),
                const SizedBox(height: AppDimens.spacingXL),
                _ExportStatus(
                  export: export,
                  busy: _busy,
                  onRequest: () => _run(() async {
                    await ref.read(exportActionsProvider).request();
                  }),
                  onShare: _share,
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppDimens.spacingM),
                    child: Text(_error!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: theme.colorScheme.error)),
                  ),
                const SizedBox(height: AppDimens.spacingL),
                Text(
                  'The file contains health information. Keep it somewhere safe and only '
                  'share it with people you trust.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}

/// Prepare → preparing… → ready to save or share (until it expires).
class _ExportStatus extends StatelessWidget {
  final DataExport? export;
  final bool busy;
  final VoidCallback onRequest;
  final void Function(DataExport) onShare;

  const _ExportStatus(
      {required this.export,
      required this.busy,
      required this.onRequest,
      required this.onShare});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final e = export;
    Widget spinnerButton(String label) => FilledButton(
          onPressed: null,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2)),
            const SizedBox(width: 12),
            Text(label),
          ]),
        );

    if (e != null && e.isProcessing) {
      return Column(children: [
        spinnerButton('Preparing your data…'),
        const SizedBox(height: 8),
        Text('This usually takes a few seconds.', style: muted),
      ]);
    }
    if (e != null && e.isReady) {
      final size = ((e.sizeBytes ?? 0) / 1024 / 1024).toStringAsFixed(1);
      return Column(children: [
        busy
            ? spinnerButton('Downloading…')
            : FilledButton.icon(
                onPressed: () => onShare(e),
                icon: const Icon(Icons.ios_share),
                label: const Text('Save or share'),
              ),
        const SizedBox(height: 8),
        Text(
            'Ready · $size MB · available until '
            '${DateFormat('d MMM, h:mm a').format(e.expiresAt!)}',
            style: muted),
      ]);
    }
    return Column(children: [
      busy
          ? spinnerButton('Starting…')
          : FilledButton(
              onPressed: onRequest, child: const Text('Prepare my data')),
      if (e?.status == 'failed')
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text('The last export didn’t work. Please try again.',
              style: muted),
        ),
      if (e?.status == 'expired')
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text('Your last export has expired.', style: muted),
        ),
    ]);
  }
}
