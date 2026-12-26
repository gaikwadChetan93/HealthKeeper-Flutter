import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/models/lab.dart';
import '../../../core/state/lab_providers.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../../core/widgets/standard_app_header.dart';
import '../body_format.dart';
import '../viewer/report_view_controller.dart';

/// The PDF or photo a lab report was read from, as uploaded. Fetched from the server
/// into memory and shown from there: it is never written to the phone.
class SourceReportScreen extends ConsumerWidget {
  final String reportId;

  const SourceReportScreen({super.key, required this.reportId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(labReportProvider(reportId));
    final r = report.valueOrNull;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          StandardAppHeader(
            title: 'Original report',
            subtitle:
                r == null ? null : 'Report of ${BodyFormat.date(r.reportDate)}',
            onBack: () => context.pop(),
          ),
          Expanded(
            child: report.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => LoadErrorView(
                error: e,
                onRetry: () => ref.invalidate(labReportProvider(reportId)),
              ),
              data: (r) => r.sourceFile == null
                  ? const _Note(
                      'This report was typed in, or its file is no longer kept, '
                      'so there is no original to show.')
                  : _File(reportId: reportId, file: r.sourceFile!),
            ),
          ),
        ],
      ),
    );
  }
}

class _File extends ConsumerWidget {
  final String reportId;
  final LabSourceFile file;

  const _File({required this.reportId, required this.file});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytes = ref.watch(labSourceProvider(reportId));
    return bytes.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => LoadErrorView(
        error: e,
        onRetry: () => ref.invalidate(labSourceProvider(reportId)),
      ),
      data: (b) => file.isPdf
          ? _PdfView(bytes: b)
          : InteractiveViewer(
              maxScale: 5,
              child: Center(
                child: Image.memory(
                  b,
                  semanticLabel: 'Photo of the lab report',
                  errorBuilder: (_, __, ___) =>
                      const _Note('This photo can’t be shown.'),
                ),
              ),
            ),
    );
  }
}

class _PdfView extends StatefulWidget {
  final Uint8List bytes;
  const _PdfView({required this.bytes});

  @override
  State<_PdfView> createState() => _PdfViewState();
}

class _PdfViewState extends State<_PdfView> {
  final _viewer = ReportViewController();
  StreamSubscription<ReportEvent>? _sub;
  ReportEvent? _result;

  @override
  void initState() {
    super.initState();
    _sub = _viewer.events.listen((e) {
      if (mounted) setState(() => _result = e);
    });
    _viewer.show(widget.bytes);
  }

  @override
  void dispose() {
    _sub?.cancel();
    _viewer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return switch (_result) {
      ReportFailed(code: 'password') => const _Note(
          'This PDF is locked with a password, so it can’t be shown here.'),
      ReportFailed() => const _Note('This PDF can’t be shown.'),
      _ => Stack(
          children: [
            Positioned.fill(child: _viewer.buildView()),
            if (_result == null)
              const Center(child: CircularProgressIndicator()),
          ],
        ),
    };
  }
}

class _Note extends StatelessWidget {
  final String text;
  const _Note(this.text);

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(text,
              style: AppTypography.bodySecondary, textAlign: TextAlign.center),
        ),
      );
}
