import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/body/anatomy_areas.dart';
import '../../../core/body/anatomy_manifest.dart';
import '../../../core/body/body_findings.dart';
import '../../../core/body/body_view_controller.dart';

List<String> _chunks(Uint8List bytes) => base64Chunks(bytes);

/// The 3D body drawn by three.js in a WebView that has no network: the page, its script
/// and the model are bundled assets (assets/anatomy/), and the page's CSP blocks any
/// connection. The page only gets anatomy, area ids, area states and display settings.
class WebViewBodyController implements BodyViewController {
  static const asset = 'assets/anatomy/viewer.html';

  /// Without a 'ready' by then, the screen carries on without 3D.
  static const readyTimeout = Duration(seconds: 20);

  final _events = StreamController<BodyEvent>.broadcast();
  final _page = Completer<void>();
  late final WebViewController _web;
  Timer? _timeout;
  bool _ready = false;
  bool _disposed = false;
  int _contextLosses = 0;

  WebViewBodyController() {
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppColors.background)
      ..addJavaScriptChannel('BodyBridge', onMessageReceived: (m) {
        final event = parseBodyEvent(m.message);
        if (event != null) _handle(event);
      })
      ..setNavigationDelegate(NavigationDelegate(
        onNavigationRequest: (r) => isAllowedViewerUrl(r.url, asset)
            ? NavigationDecision.navigate
            : NavigationDecision.prevent,
        onPageFinished: (_) {
          if (!_page.isCompleted) _page.complete();
        },
        onWebResourceError: (e) {
          if (e.isForMainFrame ?? true) _emit(const BodyUnsupported('page'));
        },
      ))
      ..loadFlutterAsset(asset);
  }

  @override
  Stream<BodyEvent> get events => _events.stream;

  void _emit(BodyEvent e) {
    if (!_disposed) _events.add(e);
  }

  void _handle(BodyEvent e) {
    switch (e) {
      case BodyReady():
        _ready = true;
        _timeout?.cancel();
      case BodyContextLost():
        // Once can happen (the system reclaims the GPU); twice and we stop trying.
        if (++_contextLosses >= 2) {
          _emit(const BodyUnsupported('context'));
          return;
        }
      default:
        break;
    }
    _emit(e);
  }

  Future<void> _run(String js) async {
    await _page.future;
    if (_disposed) return;
    try {
      await _web.runJavaScript(js);
    } on Object {
      // The page has gone or the call failed; errors carry no detail on purpose.
      _emit(const BodyError('command'));
    }
  }

  @override
  Widget buildView(BuildContext context) => WebViewWidget(
        controller: _web,
        gestureRecognizers: const {
          Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new),
        },
      );

  @override
  Future<void> load(AnatomyModel model) async {
    _ready = false;
    _timeout?.cancel();
    _timeout = Timer(readyTimeout, () {
      if (!_ready) _emit(const BodyUnsupported('timeout'));
    });
    final data = await rootBundle.load(model.assetPath);
    final bytes =
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    final chunks = await compute(_chunks, bytes);
    await _run(BodyCommands.setAreas(
        AnatomyAreas.meshesFor(model), AnatomyAreas.viewsFor(model)));
    await _run(BodyCommands.beginModel(model, bytes.length));
    for (final c in chunks) {
      await _run(BodyCommands.appendChunk(c));
    }
    await _run(BodyCommands.endModel);
  }

  @override
  Future<void> setLayers(BodyLayers layers) =>
      _run(BodyCommands.setLayers(layers));

  @override
  Future<void> setXray(bool on) => _run(BodyCommands.setXray(on));

  @override
  Future<void> setHighlights(Map<String, AreaState> states) =>
      _run(BodyCommands.setHighlights(states));

  @override
  Future<void> focus({String? area, String? key}) =>
      _run(BodyCommands.focus(area: area, key: key));

  @override
  Future<void> clearFocus() => _run(BodyCommands.clearFocus);

  @override
  Future<void> setView(BodyView view) => _run(BodyCommands.setView(view));

  @override
  Future<void> reset() => _run(BodyCommands.reset);

  @override
  Future<void> zoom(double factor) => _run(BodyCommands.zoom(factor));

  @override
  Future<void> pause() => _run(BodyCommands.pause);

  @override
  Future<void> resume() => _run(BodyCommands.resume);

  @override
  Future<String?> debugState() async {
    await _page.future;
    final result =
        await _web.runJavaScriptReturningResult(BodyCommands.debugState);
    // Android returns the string JSON-encoded once more.
    if (result is String && result.startsWith('"')) {
      return jsonDecode(result) as String;
    }
    return result.toString();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _timeout?.cancel();
    if (_page.isCompleted) {
      // Frees the GPU memory now rather than when the platform view goes.
      unawaited(
          _web.runJavaScript(BodyCommands.dispose).catchError((Object _) {}));
    }
    _disposed = true;
    unawaited(_events.close());
  }
}
