import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/state/export_providers.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/hk_primary_button.dart';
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

  @override
  void initState() {
    super.initState();
    // Downloads from an earlier visit aren't kept; "Save or share" fetches it again.
    clearExportFiles();
  }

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
    final latest = ref.watch(latestExportProvider);
    _watch(latest.valueOrNull);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          StandardAppHeader(
            title: 'Export My Data',
            onBack: () => context.pop(),
          ),
          Expanded(
            child: latest.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => LoadErrorView(
                  error: e,
                  onRetry: () => ref.invalidate(latestExportProvider)),
              data: (export) => SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimens.spacingXL),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: const Icon(
                          Icons.download_for_offline_outlined,
                          size: 38,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppDimens.spacingL),
                    Text(
                      'A copy of your data',
                      style: AppTypography.detailTitle,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Download everything Health Keeper holds for you and your family, '
                      'to keep or to take to another service.',
                      style: AppTypography.body,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppDimens.spacingXL),
                    const HkCard(
                      large: true,
                      padding: EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('WHAT’S INCLUDED',
                              style: TextStyle(fontSize: 11)),
                          SizedBox(height: 12),
                          _ExportInfoRow(
                            icon: Icons.description_outlined,
                            label:
                                'A readable summary you can open in any browser',
                          ),
                          SizedBox(height: 10),
                          _ExportInfoRow(
                            icon: Icons.data_object,
                            label:
                                'All your data in a machine-readable file (JSON)',
                          ),
                          SizedBox(height: 10),
                          _ExportInfoRow(
                            icon: Icons.people_outline_rounded,
                            label:
                                'Every family member, record, lab report and doctor',
                          ),
                          SizedBox(height: 10),
                          _ExportInfoRow(
                            icon: Icons.picture_as_pdf_outlined,
                            label: 'The report files and photos you uploaded',
                          ),
                        ],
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
                            style: AppTypography.caption
                                .copyWith(color: AppColors.error)),
                      ),
                    const SizedBox(height: AppDimens.spacingL),
                    HkCard(
                      color: AppColors.blueSoft,
                      borderColor: const Color(0xFFBFDBFE),
                      showShadow: false,
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline_rounded,
                              color: AppColors.blueAccent, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'The file contains health information. Keep it somewhere safe '
                              'and only share it with people you trust.',
                              style: AppTypography.bodySecondary
                                  .copyWith(color: AppColors.navy),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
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
    final e = export;
    Widget note(String text) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(text,
              textAlign: TextAlign.center, style: AppTypography.caption),
        );

    if (e != null && e.isProcessing) {
      return Column(children: [
        const HkPrimaryButton(
            label: 'Preparing your data…', onPressed: null, loading: true),
        note('This usually takes a few seconds.'),
      ]);
    }
    if (e != null && e.isReady) {
      final size = ((e.sizeBytes ?? 0) / 1024 / 1024).toStringAsFixed(1);
      return Column(children: [
        HkPrimaryButton(
          label: busy ? 'Downloading…' : 'Save or share',
          icon: Icons.ios_share,
          loading: busy,
          onPressed: () => onShare(e),
        ),
        note('Ready · $size MB · available until '
            '${DateFormat('d MMM, h:mm a').format(e.expiresAt!)}'),
      ]);
    }
    return Column(children: [
      HkPrimaryButton(
        label: busy ? 'Starting…' : 'Prepare my data',
        icon: Icons.download_outlined,
        loading: busy,
        onPressed: onRequest,
      ),
      if (e?.status == 'failed')
        note('The last export didn’t work. Please try again.'),
      if (e?.status == 'expired') note('Your last export has expired.'),
    ]);
  }
}

class _ExportInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ExportInfoRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: AppDimens.spacingM),
        Expanded(child: Text(label, style: AppTypography.body)),
      ],
    );
  }
}
