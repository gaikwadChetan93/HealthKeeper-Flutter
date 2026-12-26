import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/body/body_view_controller.dart';

List<String> _chunks(Uint8List bytes) => base64Chunks(bytes);

sealed class ReportEvent {
  const ReportEvent();
}

class ReportRendered extends ReportEvent {
  final int pages;
  const ReportRendered(this.pages);
}

/// 'password' (the PDF is locked) or 'unreadable'.
class ReportFailed extends ReportEvent {
  final String code;
  const ReportFailed(this.code);
}

/// Reads a message from the report page; anything unexpected is dropped.
ReportEvent? parseReportEvent(String message) {
  if (message.length > 256) return null;
  final Object? m;
  try {
    m = jsonDecode(message);
  } on FormatException {
    return null;
  }
  if (m is! Map<String, dynamic>) return null;
  return switch (m) {
    {'type': 'rendered', 'pages': final int pages} when m.length == 2 =>
      ReportRendered(pages),
    {'type': 'error', 'code': 'password'} when m.length == 2 =>
      const ReportFailed('password'),
    {'type': 'error'} when m.length <= 2 => const ReportFailed('unreadable'),
    _ => null,
  };
}

/// Shows a PDF with pdf.js in a WebView that has no network
/// (assets/report_viewer/). The file goes to the page in memory and is never saved.
class ReportViewController {
  static const asset = 'assets/report_viewer/viewer.html';

  final _events = StreamController<ReportEvent>.broadcast();
  final _page = Completer<void>();
  late final WebViewController _web;
  bool _disposed = false;

  ReportViewController() {
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppColors.surfaceMuted)
      ..addJavaScriptChannel('ReportBridge', onMessageReceived: (m) {
        final e = parseReportEvent(m.message);
        if (e != null && !_disposed) _events.add(e);
      })
      ..setNavigationDelegate(NavigationDelegate(
        onNavigationRequest: (r) => isAllowedViewerUrl(r.url, asset)
            ? NavigationDecision.navigate
            : NavigationDecision.prevent,
        onPageFinished: (_) {
          if (!_page.isCompleted) _page.complete();
        },
      ))
      ..loadFlutterAsset(asset);
  }

  Stream<ReportEvent> get events => _events.stream;

  Widget buildView() => WebViewWidget(controller: _web);

  Future<void> show(Uint8List pdf) async {
    final chunks = await compute(_chunks, pdf);
    await _page.future;
    if (_disposed) return;
    try {
      await _web.runJavaScript('HKR.begin(${pdf.length})');
      for (final c in chunks) {
        await _web.runJavaScript('HKR.append("$c")');
      }
      await _web.runJavaScript('HKR.end()');
    } on Object {
      if (!_disposed) _events.add(const ReportFailed('unreadable'));
    }
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    if (_page.isCompleted) {
      unawaited(_web.runJavaScript('HKR.clear()').catchError((Object _) {}));
    }
    unawaited(_events.close());
  }
}
