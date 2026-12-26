import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_keeper/core/body/anatomy_areas.dart';
import 'package:health_keeper/core/body/anatomy_manifest.dart';
import 'package:health_keeper/core/body/body_findings.dart';
import 'package:health_keeper/core/models/lab.dart';
import 'package:health_keeper/features/body/body_format.dart';

// Synthetic values only: no one's real results.

LabTestDef _def(String id, String category, List<BodyLink> body) => LabTestDef(
      id: id,
      name: id.toUpperCase(),
      category: category,
      unit: 'U/L',
      decimals: 0,
      aliases: const [],
      altUnits: const [],
      body: body,
    );

BodyLink _direct(String area, {String? sex}) =>
    BodyLink(area: area, kind: 'direct', sex: sex, why: 'Synthetic reason.');
BodyLink _related(String area) =>
    BodyLink(area: area, kind: 'related', why: 'Synthetic reason.');

final _catalog = LabCatalog(
  categories: const ['Liver', 'Kidney', 'Thyroid', 'Lipids', 'Blood count'],
  tests: [
    _def('alt', 'Liver', [_direct('liver')]),
    _def('ast', 'Liver', [_direct('liver')]),
    _def('alp', 'Liver', [_related('liver'), _related('bones')]),
    _def('creatinine', 'Kidney', [_direct('kidneys')]),
    _def('tsh', 'Thyroid', [_direct('thyroid'), _related('pituitary')]),
    _def('ldl', 'Lipids', [_related('heart_vessels')]),
    _def('psa', 'Prostate', [_direct('prostate', sex: 'male')]),
    _def('hemoglobin', 'Blood count', const []),
    _def('future_test', 'Liver', [_direct('appendix_area_unknown')]),
  ],
);

LabTestSummary _t(
  String testId, {
  String? flag = 'in_range',
  String category = 'Liver',
  String takenOn = '2026-03-01',
  int count = 1,
  int? flaggedCount,
  String? previousFlag,
  double? previousValue,
  String enteredUnit = 'U/L',
  bool withHistory = true,
}) {
  final flagged = const {'low', 'high', 'borderline'}.contains(flag) ? 1 : 0;
  return LabTestSummary.fromJson({
    'test_id': testId,
    'name': testId.toUpperCase(),
    'category': category,
    'count': count,
    'latest': {
      'id': 'r-$testId',
      'report_id': 'rep-$takenOn',
      'member_id': 'm1',
      'test_id': testId,
      'name': testId.toUpperCase(),
      'category': category,
      'taken_on': takenOn,
      'value': 40,
      'unit': 'U/L',
      'decimals': 0,
      'entered': {'value': 40, 'unit': enteredUnit},
      'ref_low': 0,
      'ref_high': 45,
      'flag': flag,
      'flag_label': null,
      'range_source': flag == null ? 'none' : 'report',
      'range_source_text': null,
      'version': 1,
    },
    'previous': previousValue == null
        ? null
        : {
            'value': previousValue,
            'taken_on': '2025-12-01',
            'flag': previousFlag
          },
    if (withHistory)
      'history': {
        'first_taken_on': '2025-01-01',
        'flagged_count': flaggedCount ?? flagged,
        'last_flagged_on': (flaggedCount ?? flagged) > 0 ? '2025-12-01' : null,
      },
  });
}

BodyMap _map(List<LabTestSummary> tests, {String sex = 'male'}) =>
    buildBodyMap(catalog: _catalog, tests: tests, sex: sex);

void main() {
  test('no results: every area is empty, nothing is called healthy', () {
    final m = _map(const []);
    expect(m.hasResults, isFalse);
    expect(m.highlights, isEmpty);
    expect(m.general, isEmpty);
    expect(m.areas.every((a) => a.state == AreaState.none), isTrue);
    expect(BodyFormat.areaSummary(m.area('liver')!), 'No linked results yet');
  });

  test('a directly linked result outside range marks the area', () {
    final m = _map([_t('alt', flag: 'high'), _t('ast')]);
    expect(m.area('liver')!.state, AreaState.attention);
    expect(m.area('liver')!.outsideCount, 1);
    expect(m.highlights, {'liver': AreaState.attention});
    expect(m.outsideCount, 1);
    expect(
        BodyFormat.areaSummary(m.area('liver')!), '1 of 2 tests outside range');
  });

  test('results in range, and results with no range, are info only', () {
    expect(_map([_t('alt')]).area('liver')!.state, AreaState.info);
    final noRange = _map([_t('alt', flag: null)]);
    expect(noRange.area('liver')!.state, AreaState.info);
    expect(noRange.noRangeCount, 1);
    expect(noRange.outsideCount, 0);
    expect(BodyFormat.areaSummary(noRange.area('liver')!),
        '1 test · no range to compare');
  });

  test('a risk marker outside range is related, never attention', () {
    final m = _map([_t('ldl', flag: 'high', category: 'Lipids')]);
    expect(m.area('heart_vessels')!.state, AreaState.related);
    expect(m.area('heart_vessels')!.direct, isEmpty);
  });

  test('direct results decide over related ones on the same area', () {
    expect(_map([_t('alt'), _t('alp', flag: 'high')]).area('liver')!.state,
        AreaState.related);
    expect(
        _map([_t('alt', flag: 'low'), _t('alp', flag: 'high')])
            .area('liver')!
            .state,
        AreaState.attention);
  });

  test('one test can sit on several areas, several tests on one', () {
    final m = _map([_t('alp'), _t('alt'), _t('ast')]);
    expect(m.area('liver')!.related.single.summary.testId, 'alp');
    expect(m.area('bones')!.related.single.summary.testId, 'alp');
    expect(
        m.area('liver')!.direct.map((f) => f.summary.testId), ['alt', 'ast']);
    final tsh = _map([_t('tsh', category: 'Thyroid')]);
    expect(tsh.area('thyroid')!.direct, hasLength(1));
    expect(tsh.area('pituitary')!.related, hasLength(1));
  });

  test('a link to the other body goes to the general list', () {
    final psa = _t('psa', flag: 'high', category: 'Prostate');
    final male = _map([psa]);
    expect(male.area('prostate')!.state, AreaState.attention);
    final female = _map([psa], sex: 'female');
    expect(female.area('prostate'), isNull);
    expect(female.area('ovaries'), isNotNull);
    expect(female.general.single.tests.single.testId, 'psa');
    expect(female.outsideCount, 1, reason: 'still counted, not hidden');
  });

  test('custom tests, unlinked tests and unknown areas go to general', () {
    final m = _map([
      _t('hemoglobin', category: 'Blood count'),
      _t('my_own_test', category: LabTestDef.customCategory),
      _t('future_test'),
      _t('creatinine', category: 'Kidney'),
    ]);
    expect(m.general.map((g) => g.category),
        ['Liver', 'Blood count', LabTestDef.customCategory],
        reason: 'in catalog order, unknown categories last');
    expect(m.area('kidneys')!.state, AreaState.info);
    expect(m.testCount, 4);
  });

  test('history: recurring, back in range, and earlier outside range', () {
    final recurring = _map([_t('alt', flag: 'high', count: 3, flaggedCount: 2)])
        .area('liver')!
        .direct
        .single;
    expect(recurring.isRecurring, isTrue);
    expect(recurring.isBackInRange, isFalse);

    final back = _map([_t('alt', count: 2, flaggedCount: 1)]).area('liver')!;
    expect(back.state, AreaState.history);
    expect(back.direct.single.isBackInRange, isTrue);

    // No range on the latest: can't say it's back in range, but the past is shown.
    final unknown =
        _map([_t('alt', flag: null, count: 2, flaggedCount: 1)]).area('liver')!;
    expect(unknown.state, AreaState.history);
    expect(unknown.direct.single.isBackInRange, isFalse);
  });

  test('a test missing from a later report is not treated as resolved', () {
    // TSH was high in January; March's report had only ALT. TSH's latest is still January's.
    final m = _map([
      _t('tsh', flag: 'high', category: 'Thyroid', takenOn: '2026-01-10'),
      _t('alt', takenOn: '2026-03-01'),
    ]);
    expect(m.area('thyroid')!.state, AreaState.attention);
    expect(m.latestDate, DateTime(2026, 3, 1));
  });

  test('an older server without history uses the previous flag', () {
    final f = _map([
      _t('alt',
          count: 2, previousValue: 60, previousFlag: 'high', withHistory: false)
    ]).area('liver')!.direct.single;
    expect(f.earlierOutside, 1);
    expect(f.isBackInRange, isTrue);
    expect(BodyFormat.previous(f.summary),
        'Before: 60 U/L on 1 Dec 2025 · outside range');
  });

  test('areas that need a look come first', () {
    final m = _map([
      _t('creatinine', category: 'Kidney'),
      _t('ldl', flag: 'high', category: 'Lipids'),
      _t('alt', flag: 'high'),
    ]);
    expect(m.sortedAreas.take(3).map((a) => a.area.id),
        ['liver', 'heart_vessels', 'kidneys']);
  });

  test('a value typed in another unit shows the original', () {
    final r = _t('alt', enteredUnit: 'µkat/L').latest;
    expect(BodyFormat.original(r), 'On the report: 40 µkat/L');
    expect(BodyFormat.original(_t('alt', enteredUnit: 'u/l').latest), isNull);
  });

  group('bundled bodies', () {
    final manifest = AnatomyManifest.fromJson(
        jsonDecode(File('assets/anatomy/manifest.json').readAsStringSync())
            as Map<String, dynamic>);

    for (final sex in ['male', 'female']) {
      test('every area\'s structures exist in the $sex body', () {
        final model = manifest.model(sex);
        for (final a in AnatomyAreas.all) {
          if (!a.inBody(sex)) {
            expect(a.keysIn(model), isEmpty, reason: a.id);
            continue;
          }
          for (final k in a.structures) {
            expect(model.has(k), isTrue, reason: '${a.id}: $k');
          }
          expect(a.keysIn(model), isNotEmpty, reason: a.id);
        }
        final meshes = AnatomyAreas.meshesFor(model);
        expect(meshes['bones'], isNot(contains('teeth')));
        expect(meshes['thyroid'], ['thyroid']);
        expect(AnatomyAreas.viewsFor(model)['kidneys'], 'back');
        expect(model.organCategories, contains('Endocrine'));
      });
    }

    test('every part has something to say when tapped', () {
      for (final s in manifest.model('female').structures) {
        expect(AnatomyAreas.aboutStructure(s), isNotEmpty, reason: s.key);
      }
    });
  });

  test('catalog, summary and report read the new fields, and old payloads', () {
    final c = LabCatalog.fromJson({
      'categories': ['Liver'],
      'body_areas': [
        {
          'id': 'prostate',
          'label': 'Prostate',
          'system': 'reproductive',
          'sex': 'male'
        }
      ],
      'tests': [
        {
          'id': 'alt',
          'name': 'ALT',
          'category': 'Liver',
          'unit': 'U/L',
          'body': [
            {'area': 'liver', 'kind': 'direct', 'why': 'Synthetic reason.'}
          ],
        },
        {'id': 'ast', 'name': 'AST', 'category': 'Liver', 'unit': 'U/L'},
      ],
    });
    expect(c.bodyAreas.single.sex, 'male');
    expect(c.byId('alt')!.body.single.isDirect, isTrue);
    expect(c.byId('ast')!.body, isEmpty);

    final s = _t('alt', flag: 'high', flaggedCount: 3);
    expect(s.history!.flaggedCount, 3);
    expect(s.history!.lastFlaggedOn, DateTime(2025, 12, 1));
    expect(_t('alt', withHistory: false).history, isNull);

    final report = LabReport.fromJson({
      'id': 'p1',
      'member_id': 'm1',
      'report_date': '2026-03-01',
      'result_count': 0,
      'flagged_count': 0,
      'version': 1,
      'source': 'upload',
      'source_file': {
        'name': 'scan.pdf',
        'content_type': 'application/pdf',
        'size_bytes': 10
      },
    });
    expect(report.isFromUpload, isTrue);
    expect(report.sourceFile!.isPdf, isTrue);
    final old = LabReport.fromJson({
      'id': 'p1',
      'report_date': '2026-03-01',
      'result_count': 0,
      'flagged_count': 0,
      'version': 1,
    });
    expect(old.sourceFile, isNull);
    expect(old.isFromUpload, isFalse);
  });
}
