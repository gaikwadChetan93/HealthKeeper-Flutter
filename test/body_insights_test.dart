import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:health_keeper/app/theme/app_theme.dart';
import 'package:health_keeper/core/api/api_client.dart';
import 'package:health_keeper/core/api/token_store.dart';
import 'package:health_keeper/core/auth/auth_controller.dart';
import 'package:health_keeper/core/body/anatomy_areas.dart';
import 'package:health_keeper/core/body/anatomy_manifest.dart';
import 'package:health_keeper/core/body/body_findings.dart';
import 'package:health_keeper/core/body/body_view_controller.dart';
import 'package:health_keeper/core/models/lab.dart';
import 'package:health_keeper/core/models/member.dart';
import 'package:health_keeper/core/models/record_item.dart';
import 'package:health_keeper/core/state/api_providers.dart';
import 'package:health_keeper/core/state/body_providers.dart';
import 'package:health_keeper/core/state/lab_providers.dart';
import 'package:health_keeper/core/state/lab_upload_providers.dart';
import 'package:health_keeper/features/body/body_viewer_factory.dart';
import 'package:health_keeper/features/body/screens/body_insights_screen.dart';
import 'package:health_keeper/features/body/widgets/body_disclaimer.dart';

// Synthetic people and values only.

/// Records what the screen asks of the 3D view, and lets a test send viewer events.
class FakeBodyViewController implements BodyViewController {
  final calls = <String>[];
  Map<String, AreaState>? highlights;
  final _events = StreamController<BodyEvent>.broadcast();

  void emit(BodyEvent e) => _events.add(e);

  @override
  Stream<BodyEvent> get events => _events.stream;
  @override
  Widget buildView(BuildContext context) =>
      const ColoredBox(key: Key('fake-body'), color: Colors.white);

  /// Like the real viewer, says it's ready once a body has loaded.
  @override
  Future<void> load(AnatomyModel model) async {
    calls.add('load:${model.sex}');
    emit(BodyReady(model.sex, 1));
  }

  @override
  Future<void> setLayers(BodyLayers layers) async =>
      calls.add('layers:${(layers.systems.toList()..sort()).join(',')}');
  @override
  Future<void> setXray(bool on) async => calls.add('xray:$on');
  @override
  Future<void> setHighlights(Map<String, AreaState> states) async {
    highlights = states;
    calls.add('highlights');
  }

  @override
  Future<void> focus({String? area, String? key}) async =>
      calls.add('focus:${area ?? ''}:${key ?? ''}');
  @override
  Future<void> clearFocus() async => calls.add('clearFocus');
  @override
  Future<void> setView(BodyView view) async => calls.add('view:${view.name}');
  @override
  Future<void> reset() async => calls.add('reset');
  @override
  Future<void> zoom(double factor) async => calls.add('zoom');
  @override
  Future<void> pause() async => calls.add('pause');
  @override
  Future<void> resume() async => calls.add('resume');
  @override
  Future<String?> debugState() async => null;
  @override
  void dispose() => calls.add('dispose');
}

class _StubAuth extends AuthController {
  _StubAuth()
      : super(
            ApiClient(baseUrl: 'http://localhost:8000', tokens: TokenStore())) {
    state = const AuthState(AuthStatus.signedIn,
        me: Me(
          id: 'u1',
          email: 'person@example.com',
          name: 'Test Person',
          planId: 'free',
          planFeatures: {},
          selfMemberId: 'm1',
          healthDataConsent: true,
        ));
  }

  @override
  Future<void> restore() async {}
}

Member _member(String id, String name, String sex, String relation) => Member(
      id: id,
      name: name,
      dateOfBirth: DateTime(1980, 1, 1),
      age: 46,
      sex: sex,
      relation: relation,
      version: 1,
    );

final _members = [
  _member('m1', 'Asha Test', 'male', 'self'),
  _member('m2', 'Meera Test', 'female', 'parent'),
  _member('m3', 'Sam Test', 'other', 'sibling'),
];

class _Members extends MembersNotifier {
  @override
  Future<List<Member>> build() async => _members;
}

const _catalog = LabCatalog(categories: [
  'Liver',
  'Kidney',
  'Blood count'
], tests: [
  LabTestDef(
    id: 'alt',
    name: 'ALT (SGPT)',
    category: 'Liver',
    unit: 'U/L',
    decimals: 0,
    aliases: [],
    altUnits: [],
    body: [
      BodyLink(area: 'liver', kind: 'direct', why: 'Synthetic liver reason.')
    ],
  ),
  LabTestDef(
    id: 'creatinine',
    name: 'Creatinine',
    category: 'Kidney',
    unit: 'mg/dL',
    decimals: 2,
    aliases: [],
    altUnits: [],
    body: [BodyLink(area: 'kidneys', kind: 'direct', why: 'Synthetic reason.')],
  ),
  LabTestDef(
    id: 'hemoglobin',
    name: 'Hemoglobin',
    category: 'Blood count',
    unit: 'g/dL',
    decimals: 1,
    aliases: [],
    altUnits: [],
  ),
]);

LabTestSummary _summary(String testId, String name, String category,
        {String? flag,
        double value = 1,
        String unit = 'U/L',
        String on = '2026-03-03'}) =>
    LabTestSummary.fromJson({
      'test_id': testId,
      'name': name,
      'category': category,
      'count': 1,
      'latest': {
        'id': 'r-$testId',
        'report_id': 'rep-$on',
        'member_id': 'm1',
        'test_id': testId,
        'name': name,
        'category': category,
        'taken_on': on,
        'value': value,
        'unit': unit,
        'decimals': 0,
        'entered': {'value': value, 'unit': unit},
        'ref_low': 0,
        'ref_high': 45,
        'flag': flag,
        'flag_label': null,
        'range_source': 'report',
        'range_source_text': null,
        'version': 1,
      },
      'previous': null,
      'history': {
        'first_taken_on': on,
        'flagged_count': flag == 'high' ? 1 : 0,
        'last_flagged_on': flag == 'high' ? on : null,
      },
    });

LabReport _report(String date, {bool upload = false, int flagged = 0}) =>
    LabReport.fromJson({
      'id': 'rep-$date',
      'member_id': 'm1',
      'report_date': date,
      'result_count': 2,
      'flagged_count': flagged,
      'version': 1,
      'source': upload ? 'upload' : 'manual',
      'source_file': upload
          ? {
              'name': 'x.pdf',
              'content_type': 'application/pdf',
              'size_bytes': 9
            }
          : null,
    }, memberId: 'm1');

final _manifest = AnatomyManifest.fromJson(
    jsonDecode(File('assets/anatomy/manifest.json').readAsStringSync())
        as Map<String, dynamic>);

class _Setup {
  final viewer = FakeBodyViewController();
  final asOfAsked = <DateTime?>[];
  Map<String, List<LabTestSummary>> tests = {
    'm1': [
      _summary('alt', 'ALT (SGPT)', 'Liver', flag: 'high', value: 68),
      _summary('creatinine', 'Creatinine', 'Kidney',
          flag: 'in_range', value: 0.9, unit: 'mg/dL'),
      _summary('hemoglobin', 'Hemoglobin', 'Blood count',
          flag: 'in_range', value: 14, unit: 'g/dL'),
    ],
  };
  Object? error;

  List<Override> overrides() => [
        authProvider.overrideWith((_) => _StubAuth()),
        membersProvider.overrideWith(_Members.new),
        labCatalogProvider.overrideWith((_) async => _catalog),
        anatomyManifestProvider.overrideWith((_) async => _manifest),
        bodyViewControllerFactoryProvider.overrideWithValue(() => viewer),
        labSummaryAsOfProvider.overrideWith((ref, key) async {
          asOfAsked.add(key.asOf);
          if (error != null) throw error!;
          return tests[key.memberId] ?? const [];
        }),
        labReportsProvider.overrideWith((ref, memberId) async =>
            memberId == 'm1'
                ? [
                    _report('2026-03-03', upload: true, flagged: 1),
                    _report('2025-10-01')
                  ]
                : const []),
        labUploadsProvider.overrideWith((ref, memberId) async => const []),
      ];
}

Widget _wrap(_Setup s,
    {double textScale = 1.0, String memberId = 'm1', String? area}) {
  final router = GoRouter(
    initialLocation: '/test',
    routes: [
      GoRoute(
        path: '/test',
        builder: (_, __) =>
            BodyInsightsScreen(memberId: memberId, initialArea: area),
      ),
      GoRoute(
          path: '/lab-report/:id', builder: (_, __) => const Text('report')),
      GoRoute(
          path: '/lab-report/:id/original',
          builder: (_, __) => const Text('original')),
    ],
  );
  return ProviderScope(
    overrides: s.overrides(),
    child: MaterialApp.router(
      theme: AppTheme.light(),
      routerConfig: router,
      builder: (context, c) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: c!,
      ),
    ),
  );
}

Future<void> _pump(WidgetTester tester, Widget w,
    {Size size = const Size(412, 915)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(w);
  await tester.pumpAndSettle();
}

Future<void> _scrollTo(WidgetTester tester, Finder f) async {
  await tester.scrollUntilVisible(f, 200,
      scrollable: find.byType(Scrollable).last);
  await tester.pumpAndSettle();
}

void main() {
  for (final (size, scale) in [
    (const Size(360, 640), 1.0),
    (const Size(412, 915), 1.0),
    (const Size(360, 800), 2.0),
  ]) {
    testWidgets('renders cleanly at ${size.width}x${size.height}, text $scale',
        (tester) async {
      final s = _Setup();
      await _pump(tester, _wrap(s, textScale: scale), size: size);
      expect(tester.takeException(), isNull);
      await _scrollTo(tester, find.text('Liver'));
      await tester.tap(find.text('Liver'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await _scrollTo(tester, find.text('68 U/L'));
      expect(find.text('68 U/L'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('no results: explore the body, nothing shown as healthy',
      (tester) async {
    final s = _Setup()..tests = {};
    await _pump(tester, _wrap(s));
    expect(s.viewer.calls, contains('load:male'));
    expect(find.text('No lab results yet'), findsOneWidget);
    expect(find.text('Explore the body'), findsOneWidget);
    expect(find.text('No linked results yet'), findsWidgets);
    expect(s.viewer.highlights, isEmpty);
    await _scrollTo(tester, find.text(bodyDisclaimerText));
    expect(find.text(bodyDisclaimerText), findsOneWidget);
  });

  testWidgets('results are laid on the body and listed', (tester) async {
    final s = _Setup();
    await _pump(tester, _wrap(s));
    expect(s.viewer.highlights,
        {'liver': AreaState.attention, 'kidneys': AreaState.info});
    expect(find.text('1 of 3 tests outside their range'), findsOneWidget);
    expect(find.text('1 of 1 test outside range'), findsOneWidget);
    await _scrollTo(tester, find.text('Hemoglobin'));
    expect(find.text('Not linked to one body area'), findsOneWidget);
  });

  testWidgets('an area shows its values, range, date, reason and report',
      (tester) async {
    final s = _Setup();
    await _pump(tester, _wrap(s));
    s.viewer.emit(const BodyReady('male', 1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Liver'));
    await tester.pumpAndSettle();
    expect(s.viewer.calls, contains('focus:liver:'));
    expect(find.text('68 U/L'), findsOneWidget);
    expect(find.text('Report range 0–45 U/L'), findsOneWidget);
    expect(find.textContaining('Taken 3 Mar 2026'), findsOneWidget);
    expect(
        find.textContaining('read from your uploaded report'), findsOneWidget);
    expect(find.textContaining('Synthetic liver reason.'), findsOneWidget);
    expect(find.text('Original'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(s.viewer.calls.last, 'clearFocus');
    expect(find.text('Body areas'), findsOneWidget);
  });

  testWidgets('taps on the body select areas and parts', (tester) async {
    final s = _Setup();
    await _pump(tester, _wrap(s));
    s.viewer.emit(const BodyReady('male', 1));
    await tester.pumpAndSettle();
    expect(s.viewer.calls, containsAll(['layers:organs,skin', 'xray:true']));

    s.viewer.emit(const BodySelected('kidneys', 'kidney_l'));
    await tester.pumpAndSettle();
    expect(find.text('Results linked with the kidneys'), findsOneWidget);

    s.viewer.emit(const BodySelected(null, 'stomach'));
    await tester.pumpAndSettle();
    expect(find.text('Stomach'), findsOneWidget);
    expect(
        find.text('No lab tests are linked with this part.'), findsOneWidget);
    expect(s.viewer.calls.last, 'focus::stomach');

    s.viewer.emit(const BodyCleared());
    await tester.pumpAndSettle();
    expect(find.text('Body areas'), findsOneWidget);
  });

  testWidgets('the controls drive the 3D view', (tester) async {
    final s = _Setup();
    await _pump(tester, _wrap(s));
    s.viewer.emit(const BodyReady('male', 1));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('X-ray on: see inside'));
    await tester.tap(find.byTooltip('Zoom in'));
    await tester.tap(find.byTooltip('Reset view'));
    await tester.pumpAndSettle();
    expect(s.viewer.calls, containsAll(['xray:false', 'zoom', 'reset']));

    await tester.tap(find.byTooltip('Layers'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Skeleton'));
    await tester.pumpAndSettle();
    expect(s.viewer.calls.last, 'layers:skeleton,skin');
  });

  testWidgets('without 3D, everything is still in the lists', (tester) async {
    final s = _Setup();
    await _pump(tester, _wrap(s));
    s.viewer.emit(const BodyUnsupported('webgl'));
    await tester.pumpAndSettle();
    expect(find.text('The 3D view isn’t available on this device'),
        findsOneWidget);
    expect(find.byKey(const Key('fake-body')), findsNothing);
    await tester.tap(find.text('Liver'));
    await tester.pumpAndSettle();
    expect(find.text('68 U/L'), findsOneWidget);
  });

  testWidgets('a report date shows the body as it was then', (tester) async {
    final s = _Setup();
    await _pump(tester, _wrap(s));
    final chip = find.widgetWithText(ChoiceChip, '1 Oct 2025');
    await _scrollTo(tester, chip);
    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(s.asOfAsked, contains(DateTime(2025, 10, 1)));
    expect(find.text('Showing results up to 1 Oct 2025'), findsOneWidget);
  });

  testWidgets('switching member clears the selection and loads their body',
      (tester) async {
    final s = _Setup();
    await _pump(tester, _wrap(s, area: 'liver'));
    expect(find.text('Results linked with the liver'), findsOneWidget);
    await tester.tap(find.text('Meera'));
    await tester.pumpAndSettle();
    expect(find.text('Results linked with the liver'), findsNothing);
    expect(s.viewer.calls, contains('load:female'));
    expect(s.viewer.highlights, isEmpty);
  });

  testWidgets('someone not recorded as male or female can pick the body',
      (tester) async {
    final s = _Setup();
    await _pump(tester, _wrap(s, memberId: 'm3'));
    expect(s.viewer.calls, contains('load:female'));
    await tester.tap(find.text('Male'));
    await tester.pumpAndSettle();
    expect(s.viewer.calls, contains('load:male'));
  });

  testWidgets('a load error offers a retry', (tester) async {
    final s = _Setup()..error = Exception('offline');
    await _pump(tester, _wrap(s));
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('leaving the screen frees the viewer', (tester) async {
    final s = _Setup();
    await _pump(tester, _wrap(s));
    await tester.pumpWidget(const SizedBox());
    expect(s.viewer.calls.last, 'dispose');
  });

  test('every area the catalog may name has a place in the app', () {
    for (final id in const [
      'liver',
      'gallbladder',
      'pancreas',
      'kidneys',
      'thyroid',
      'pituitary',
      'adrenals',
      'heart_vessels',
      'bones',
      'muscles',
      'prostate',
      'ovaries',
      'male_reproductive',
    ]) {
      expect(AnatomyAreas.byId(id), isNotNull, reason: id);
    }
  });
}
