import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_keeper/core/body/anatomy_areas.dart';
import 'package:health_keeper/core/body/body_findings.dart';
import 'package:health_keeper/core/body/body_view_controller.dart';
import 'package:health_keeper/features/body/viewer/report_view_controller.dart';

void main() {
  group('messages from the viewer', () {
    test('each kind is read', () {
      expect(parseBodyEvent('{"type":"ready","sex":"male","triangles":12}'),
          isA<BodyReady>().having((e) => e.triangles, 'triangles', 12));
      expect(parseBodyEvent('{"type":"selected","area":"liver","key":"liver"}'),
          isA<BodySelected>().having((e) => e.area, 'area', 'liver'));
      expect(parseBodyEvent('{"type":"selected","area":null,"key":"stomach"}'),
          isA<BodySelected>().having((e) => e.area, 'area', isNull));
      expect(parseBodyEvent('{"type":"cleared"}'), isA<BodyCleared>());
      expect(parseBodyEvent('{"type":"unsupported","reason":"webgl"}'),
          isA<BodyUnsupported>());
      expect(parseBodyEvent('{"type":"contextLost"}'), isA<BodyContextLost>());
      expect(
          parseBodyEvent('{"type":"error","code":"model"}'), isA<BodyError>());
    });

    test('anything else is dropped', () {
      for (final m in [
        'not json',
        '[]',
        '{"type":"unknown"}',
        // Extra fields are refused, so nothing personal can ride along.
        '{"type":"selected","area":"liver","key":"liver","value":"68"}',
        '{"type":"cleared","name":"x"}',
        '{"type":"selected","area":"liver","key":"<b>liver</b>"}',
        '{"type":"selected","area":"liver"}',
        '{"type":"error","code":"${'x' * 600}"}',
      ]) {
        expect(parseBodyEvent(m), isNull, reason: m);
      }
    });

    test('the allowed fields are the same as the viewer\'s own list', () {
      // tool/anatomy/viewer/logic.mjs OUTGOING, which the viewer checks before posting.
      final js = File('tool/anatomy/viewer/logic.mjs').readAsStringSync();
      final block = RegExp(r'export const OUTGOING = \{([^}]*)\}')
          .firstMatch(js)!
          .group(1)!;
      final fromJs = {
        for (final m in RegExp(r'(\w+): \[([^\]]*)\]').allMatches(block))
          m.group(1)!: {
            for (final k in RegExp(r"'(\w+)'").allMatches(m.group(2)!))
              k.group(1)!
          }
      };
      expect(fromJs, bodyMessageKeys);
    });

    test('report viewer messages', () {
      expect(parseReportEvent('{"type":"rendered","pages":2}'),
          isA<ReportRendered>().having((e) => e.pages, 'pages', 2));
      expect(parseReportEvent('{"type":"error","code":"password"}'),
          isA<ReportFailed>().having((e) => e.code, 'code', 'password'));
      expect(parseReportEvent('{"type":"error","code":"unreadable"}'),
          isA<ReportFailed>().having((e) => e.code, 'code', 'unreadable'));
      expect(
          parseReportEvent('{"type":"rendered","pages":2,"text":"x"}'), isNull);
      expect(parseReportEvent('oops'), isNull);
    });
  });

  group('commands to the viewer', () {
    test('carry only area ids, states and settings', () {
      final js = BodyCommands.setHighlights(
          {'liver': AreaState.attention, 'kidneys': AreaState.info});
      final arg = jsonDecode(
          jsonDecode(js.substring('HK.setHighlights('.length, js.length - 1))
              as String) as Map<String, dynamic>;
      expect(arg, {'liver': 'attention', 'kidneys': 'info'});
      expect(BodyCommands.setView(BodyView.back), 'HK.setView("back")');
      expect(BodyCommands.setXray(false), 'HK.setXray(false)');
      expect(BodyCommands.zoom(1.4), 'HK.zoom(1.400)');
    });

    test('text is quoted, so it can\'t break out of the call', () {
      expect(BodyCommands.focus(area: 'x"); alert(1); ("'),
          r'HK.focus("x\"); alert(1); (\"", "")');
    });

    test('layers are sent as the viewer expects them', () {
      final json = jsonDecode(jsonDecode(
              BodyCommands.setLayers(BodyLayers.organs)
                  .replaceFirst('HK.setLayers(', '')
                  .replaceFirst(RegExp(r'\)$'), '')) as String)
          as Map<String, dynamic>;
      expect(json['systems'], containsAll(['skin', 'organs']));
      expect(json['organCategories'], isNull);
      expect(json['extraKeys'], contains('aorta'));
    });

    test('a model is sent in pieces that decode on their own', () {
      final bytes = Uint8List.fromList(List.generate(1000, (i) => i % 251));
      final chunks = base64Chunks(bytes, chunkBytes: 300);
      expect(chunks, hasLength(4));
      for (final c in chunks.take(3)) {
        expect(c.contains('='), isFalse);
      }
      expect([for (final c in chunks) ...base64Decode(c)], bytes);
    });
  });

  group('layers', () {
    const all = ['Digestive', 'Endocrine', 'Respiratory'];

    test('switching systems and organ groups', () {
      final noSkin = BodyLayers.organs.withSystem('skin', false);
      expect(noSkin.systems, {'organs'});
      final noDigestive =
          BodyLayers.organs.withOrganCategory('Digestive', false, all);
      expect(noDigestive.organCategories, {'Endocrine', 'Respiratory'});
      expect(noDigestive.showsOrganCategory('Digestive'), isFalse);
      // Turning the last one back on means "all" again.
      expect(
          noDigestive.withOrganCategory('Digestive', true, all).organCategories,
          isNull);
      expect(noDigestive.withOrganCategory('Digestive', true, all),
          BodyLayers.organs);
    });
  });

  group('the viewer pages may only show themselves', () {
    const asset = 'assets/anatomy/viewer.html';

    test('their own page is allowed', () {
      expect(
          isAllowedViewerUrl(
              'file:///android_asset/flutter_assets/assets/anatomy/viewer.html',
              asset),
          isTrue);
      expect(
          isAllowedViewerUrl(
              'file:///private/var/containers/Bundle/Application/X/Runner.app/'
              'Frameworks/App.framework/flutter_assets/assets/anatomy/viewer.html',
              asset),
          isTrue);
      expect(isAllowedViewerUrl('about:blank', asset), isTrue);
    });

    test('everything else is refused', () {
      for (final url in [
        'https://example.com/',
        'http://localhost:8000/v1/me',
        'file:///android_asset/flutter_assets/assets/anatomy/other.html',
        'file:///android_asset/flutter_assets/assets/anatomy/viewer.html?x=1',
        'file:///android_asset/flutter_assets/assets/x/../anatomy/viewer.html',
        'data:text/html,<p>hi</p>',
        'javascript:alert(1)',
        'intent://scan/#Intent;scheme=zxing;end',
      ]) {
        expect(isAllowedViewerUrl(url, asset), isFalse, reason: url);
      }
    });
  });
}
