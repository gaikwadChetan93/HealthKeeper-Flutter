import 'dart:convert';
import 'dart:typed_data';

import 'anatomy_areas.dart';
import 'anatomy_manifest.dart';
import 'body_findings.dart';
import 'body_view_controller.dart' show BodyLayers;

// What passes between the app and the 3D viewer page (tool/anatomy/viewer/main.mjs).
// Only anatomy ids, area states and display settings: never values, names or dates.

// ─── Messages from the viewer ───────────────────────────────────

/// What the viewer can tell the app. It only ever names anatomy: no values, names or dates.
sealed class BodyEvent {
  const BodyEvent();
}

class BodyReady extends BodyEvent {
  final String sex;
  final int triangles;
  const BodyReady(this.sex, this.triangles);
}

/// A tap on a structure; [area] is null for a part no area covers.
class BodySelected extends BodyEvent {
  final String? area;
  final String key;
  const BodySelected(this.area, this.key);
}

/// A tap on empty space.
class BodyCleared extends BodyEvent {
  const BodyCleared();
}

/// No 3D on this device (no WebGL, or the viewer didn't start in time).
class BodyUnsupported extends BodyEvent {
  final String reason;
  const BodyUnsupported(this.reason);
}

class BodyContextLost extends BodyEvent {
  const BodyContextLost();
}

class BodyContextRestored extends BodyEvent {
  const BodyContextRestored();
}

class BodyError extends BodyEvent {
  final String code;
  const BodyError(this.code);
}

/// The keys each message may carry: the same list as OUTGOING in logic.mjs.
const bodyMessageKeys = <String, Set<String>>{
  'ready': {'type', 'sex', 'triangles'},
  'selected': {'type', 'area', 'key'},
  'cleared': {'type'},
  'unsupported': {'type', 'reason'},
  'contextLost': {'type'},
  'contextRestored': {'type'},
  'error': {'type', 'code'},
};

final _token = RegExp(r'^[a-z0-9_]{1,40}$');

/// Reads a message from the viewer. Anything unexpected (unknown type, extra keys,
/// anything but short anatomy ids) is dropped.
BodyEvent? parseBodyEvent(String message) {
  if (message.length > 512) return null;
  final Object? decoded;
  try {
    decoded = jsonDecode(message);
  } on FormatException {
    return null;
  }
  if (decoded is! Map<String, dynamic>) return null;
  final Map<String, dynamic> m = decoded;
  final type = m['type'];
  final allowed = bodyMessageKeys[type];
  if (allowed == null || !allowed.containsAll(m.keys)) return null;
  String? token(String k) {
    final v = m[k];
    return v is String && _token.hasMatch(v) ? v : null;
  }

  return switch (type) {
    'ready' => BodyReady(
        token('sex') ?? '', m['triangles'] is int ? m['triangles'] as int : 0),
    'selected' =>
      token('key') == null ? null : BodySelected(token('area'), token('key')!),
    'cleared' => const BodyCleared(),
    'unsupported' => BodyUnsupported(token('reason') ?? 'unknown'),
    'contextLost' => const BodyContextLost(),
    'contextRestored' => const BodyContextRestored(),
    'error' => BodyError(token('code') ?? 'unknown'),
    _ => null,
  };
}

// ─── Commands to the viewer ─────────────────────────────────────

/// JavaScript sent to the viewer page (window.HK in tool/anatomy/viewer/main.mjs).
/// Only anatomy ids, area states and display settings go in.
class BodyCommands {
  BodyCommands._();

  static String _s(String v) => jsonEncode(v);

  static String setAreas(
          Map<String, List<String>> areas, Map<String, String> views) =>
      'HK.setAreas(${_s(jsonEncode({'areas': areas, 'views': views}))})';

  static String beginModel(AnatomyModel model, int byteLength) =>
      'HK.beginModel(${_s(model.sex)}, $byteLength, ${_s(model.structuresJson())})';

  /// [b64] is plain base64 (A–Z, a–z, 0–9, +, /, =), so it needs no escaping.
  static String appendChunk(String b64) => 'HK.appendChunk("$b64")';

  static const endModel = 'HK.endModel()';

  static String setLayers(BodyLayers layers) =>
      'HK.setLayers(${_s(jsonEncode(layers.toJson()))})';

  static String setXray(bool on) => 'HK.setXray($on)';

  static String setHighlights(Map<String, AreaState> states) =>
      'HK.setHighlights(${_s(jsonEncode({
            for (final e in states.entries) e.key: e.value.name
          }))})';

  static String focus({String? area, String? key}) =>
      'HK.focus(${_s(area ?? '')}, ${_s(key ?? '')})';

  static const clearFocus = 'HK.clearFocus()';

  static String setView(BodyView view) => 'HK.setView(${_s(view.name)})';

  static const reset = 'HK.reset()';

  static String zoom(double factor) => 'HK.zoom(${factor.toStringAsFixed(3)})';

  static const pause = 'HK.pause()';
  static const resume = 'HK.resume()';
  static const dispose = 'HK.dispose()';
  static const debugState = 'HK.debugState()';
}

/// Splits a file into base64 pieces small enough for one JavaScript call each.
/// Each piece is a whole number of 3-byte groups, so pieces decode on their own.
List<String> base64Chunks(Uint8List bytes, {int chunkBytes = 384 * 1024}) {
  assert(chunkBytes % 3 == 0);
  return [
    for (var o = 0; o < bytes.length; o += chunkBytes)
      base64Encode(Uint8List.sublistView(
          bytes, o, (o + chunkBytes).clamp(0, bytes.length)))
  ];
}

/// The viewer pages may only show themselves: every other navigation is refused.
bool isAllowedViewerUrl(String url, String assetPath) {
  if (url == 'about:blank') return true;
  // Uri would resolve "..", so look at the text as given.
  if (url.contains('..') || url.contains('%2e') || url.contains('%2E')) {
    return false;
  }
  final uri = Uri.tryParse(url);
  if (uri == null || uri.scheme != 'file' || uri.hasQuery) return false;
  final path = Uri.decodeFull(uri.path);
  return path.endsWith('/flutter_assets/$assetPath');
}
