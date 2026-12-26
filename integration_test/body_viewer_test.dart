// Runs the real Body Insights viewers (WebView + WebGL + pdf.js) on a device:
//   flutter test integration_test/body_viewer_test.dart -d <emulator id>
// Needs no API or sign-in: it drives the viewers directly with synthetic input.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'package:health_keeper/core/body/anatomy_areas.dart';
import 'package:health_keeper/core/body/anatomy_manifest.dart';
import 'package:health_keeper/core/body/body_findings.dart';
import 'package:health_keeper/core/body/body_view_controller.dart';
import 'package:health_keeper/features/body/viewer/report_view_controller.dart';
import 'package:health_keeper/features/body/viewer/webview_body_controller.dart';

Future<void> _wait(WidgetTester tester, Duration d) async {
  final end = DateTime.now().add(d);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 50));
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
}

Future<void> _until(WidgetTester tester, bool Function() done,
    {Duration timeout = const Duration(seconds: 45)}) async {
  final end = DateTime.now().add(timeout);
  while (!done() && DateTime.now().isBefore(end)) {
    await _wait(tester, const Duration(milliseconds: 200));
  }
}

Future<Map<String, dynamic>> _state(BodyViewController v) async =>
    jsonDecode((await v.debugState())!) as Map<String, dynamic>;

/// A one-page PDF with a line of made-up text.
Uint8List _syntheticPdf() {
  const content = 'BT /F1 18 Tf 24 100 Td (Synthetic test page) Tj ET';
  final objects = [
    '<< /Type /Catalog /Pages 2 0 R >>',
    '<< /Type /Pages /Kids [3 0 R] /Count 1 >>',
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 300 200] /Contents 4 0 R '
        '/Resources << /Font << /F1 5 0 R >> >> >>',
    '<< /Length ${content.length} >>\nstream\n$content\nendstream',
    '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>',
  ];
  final out = StringBuffer('%PDF-1.4\n');
  final offsets = <int>[];
  for (var i = 0; i < objects.length; i++) {
    offsets.add(out.length);
    out.write('${i + 1} 0 obj\n${objects[i]}\nendobj\n');
  }
  final xref = out.length;
  out.write('xref\n0 ${objects.length + 1}\n0000000000 65535 f \n');
  for (final o in offsets) {
    out.write('${o.toString().padLeft(10, '0')} 00000 n \n');
  }
  out.write('trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\n'
      'startxref\n$xref\n%%EOF\n');
  return Uint8List.fromList(latin1.encode(out.toString()));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the 3D body loads, highlights, turns, focuses and picks',
      (tester) async {
    final viewer = WebViewBodyController();
    final events = <BodyEvent>[];
    final sub = viewer.events.listen(events.add);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 360,
            height: 560,
            child: Builder(builder: viewer.buildView),
          ),
        ),
      ),
    ));
    final manifest = AnatomyManifest.fromJson(jsonDecode(
            await rootBundle.loadString('assets/anatomy/manifest.json'))
        as Map<String, dynamic>);

    final started = DateTime.now();
    await viewer.load(manifest.model('male'));
    await _until(tester,
        () => events.any((e) => e is BodyReady || e is BodyUnsupported));
    final loadTime = DateTime.now().difference(started);
    expect(events.whereType<BodyUnsupported>(), isEmpty);
    final ready = events.whereType<BodyReady>().single;
    expect(ready.sex, 'male');
    expect(ready.triangles, greaterThan(100000));
    // ignore: avoid_print
    print('BODY_LOAD_MS ${loadTime.inMilliseconds} '
        'TRIANGLES ${ready.triangles}');

    await viewer.setHighlights(
        {'liver': AreaState.attention, 'kidneys': AreaState.info});
    await _wait(tester, const Duration(seconds: 1));
    var s = await _state(viewer);
    expect(s['ready'], isTrue);
    expect(s['highlights'], {'liver': 'attention', 'kidneys': 'info'});
    expect((s['looks'] as Map)['liver'], greaterThan(0.5));
    expect(s['visible'], greaterThan(10));
    expect(s['frames'], greaterThan(0));

    await viewer.setView(BodyView.back);
    await _wait(tester, const Duration(milliseconds: 1500));
    s = await _state(viewer);
    var cam = s['camera'] as Map;
    expect((cam['position'] as List)[2], lessThan((cam['target'] as List)[2]));

    final before = cam['distance'] as num;
    await viewer.zoom(1.4);
    await _wait(tester, const Duration(milliseconds: 1200));
    cam = (await _state(viewer))['camera'] as Map;
    expect(cam['distance'] as num, lessThan(before));

    await viewer.focus(area: 'kidneys');
    await _wait(tester, const Duration(milliseconds: 1500));
    expect((await _state(viewer))['focusArea'], 'kidneys');

    await viewer.setLayers(BodyLayers.skeleton);
    await _wait(tester, const Duration(milliseconds: 300));
    expect(((await _state(viewer))['layers'] as Map)['systems'],
        containsAll(['skin', 'skeleton']));
    await viewer.setLayers(BodyLayers.organs);

    await viewer.reset();
    await _wait(tester, const Duration(milliseconds: 1500));
    s = await _state(viewer);
    expect(s['focusArea'], isNull);
    cam = s['camera'] as Map;
    expect(
        (cam['position'] as List)[2], greaterThan((cam['target'] as List)[2]));

    // A tap on the middle of the body picks an organ (the X-ray skin isn't pickable).
    events.clear();
    final centre = tester.getCenter(find.byType(WebViewWidget));
    await tester.tapAt(centre);
    await _until(tester, () => events.isNotEmpty,
        timeout: const Duration(seconds: 5));
    final picked = events.whereType<BodySelected>().firstOrNull;
    expect(picked, isNotNull, reason: 'events: $events');
    // ignore: avoid_print
    print('PICKED ${picked!.key} AREA ${picked.area}');

    await viewer.pause();
    await _wait(tester, const Duration(milliseconds: 300));
    s = await _state(viewer);
    expect(s['paused'], isTrue);
    final frames = s['frames'] as int;
    await viewer.zoom(1.2);
    await _wait(tester, const Duration(milliseconds: 600));
    expect((await _state(viewer))['frames'], frames,
        reason: 'no drawing while paused');
    await viewer.resume();
    await _wait(tester, const Duration(milliseconds: 600));
    expect((await _state(viewer))['frames'] as int, greaterThan(frames));

    // The female body loads in the same page.
    events.clear();
    await viewer.load(manifest.model('female'));
    await _until(tester, () => events.any((e) => e is BodyReady));
    expect((await _state(viewer))['sex'], 'female');

    viewer.dispose();
    await sub.cancel();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a PDF report is shown from memory', (tester) async {
    final viewer = ReportViewController();
    final events = <ReportEvent>[];
    final sub = viewer.events.listen(events.add);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: SizedBox.expand(child: viewer.buildView())),
    ));
    await viewer.show(_syntheticPdf());
    await _until(tester, () => events.isNotEmpty,
        timeout: const Duration(seconds: 30));
    expect(events.single, isA<ReportRendered>());
    expect((events.single as ReportRendered).pages, 1);

    events.clear();
    await viewer.show(Uint8List.fromList(utf8.encode('not a pdf')));
    await _until(tester, () => events.isNotEmpty,
        timeout: const Duration(seconds: 30));
    expect(events.single, isA<ReportFailed>());

    viewer.dispose();
    await sub.cancel();
    await tester.pumpWidget(const SizedBox());
  });

  test('every area is known to the viewer bundle', () async {
    final manifest = AnatomyManifest.fromJson(jsonDecode(
            await rootBundle.loadString('assets/anatomy/manifest.json'))
        as Map<String, dynamic>);
    expect(AnatomyAreas.meshesFor(manifest.model('female')), isNotEmpty);
  });
}
