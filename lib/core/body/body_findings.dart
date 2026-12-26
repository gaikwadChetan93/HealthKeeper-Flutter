import '../models/lab.dart';
import 'anatomy_areas.dart';

/// How an area is drawn. There is no red and no score: results are only compared with
/// a range (the lab's, or a guideline's), and there is no validated severity scale.
enum AreaState {
  /// No linked results. Says nothing about health.
  none,

  /// Linked results, none of them outside their range now (or no range to compare with).
  info,

  /// The latest result of a directly linked test is outside its range.
  attention,

  /// Only loosely linked tests (risk markers) are outside their range.
  related,

  /// Nothing outside range now, but an earlier result was.
  history,
}

/// A test result shown on an area, with why the test is linked with it.
class BodyFinding {
  final LabTestSummary summary;
  final BodyLink link;

  const BodyFinding(this.summary, this.link);

  LabResultItem get latest => summary.latest;

  bool get isOutside => latest.isFlagged;

  /// Results before the latest one that were outside their range. A test that is
  /// missing from a later report doesn't count as back in range: only its own results do.
  int get earlierOutside {
    final history = summary.history;
    if (history != null) {
      return (history.flaggedCount - (isOutside ? 1 : 0)).clamp(0, 1 << 30);
    }
    const flagged = {'low', 'high', 'borderline'};
    return flagged.contains(summary.previousFlag) ? 1 : 0;
  }

  /// Outside range now and before.
  bool get isRecurring => isOutside && earlierOutside > 0;

  /// The latest result is in range and an earlier one wasn't.
  bool get isBackInRange => latest.flag == 'in_range' && earlierOutside > 0;
}

/// Everything linked with one area of the body.
class AreaFindings {
  final AnatomyArea area;
  final List<BodyFinding> direct;
  final List<BodyFinding> related;

  const AreaFindings(
      {required this.area, this.direct = const [], this.related = const []});

  List<BodyFinding> get all => [...direct, ...related];

  bool get isEmpty => direct.isEmpty && related.isEmpty;

  int get outsideCount => all.where((f) => f.isOutside).length;

  DateTime? get latestDate => _latest(all.map((f) => f.latest.takenOn));

  AreaState get state {
    if (isEmpty) return AreaState.none;
    if (direct.any((f) => f.isOutside)) return AreaState.attention;
    if (related.any((f) => f.isOutside)) return AreaState.related;
    if (all.any((f) => f.earlierOutside > 0)) return AreaState.history;
    return AreaState.info;
  }
}

/// Results not shown on the body, grouped by the catalog's panel (blood count, sugar, ...).
class GeneralGroup {
  final String category;
  final List<LabTestSummary> tests;

  const GeneralGroup(this.category, this.tests);

  int get outsideCount => tests.where((t) => t.latest.isFlagged).length;
}

/// One member's results laid out on a body.
class BodyMap {
  /// The body shown: 'male' or 'female'.
  final String sex;

  /// Every area in this body, in [AnatomyAreas.all] order, with or without results.
  final List<AreaFindings> areas;
  final List<GeneralGroup> general;
  final int testCount;
  final int outsideCount;

  /// Latest results with no range to compare with: neither in nor out of range.
  final int noRangeCount;
  final DateTime? latestDate;

  const BodyMap({
    required this.sex,
    required this.areas,
    required this.general,
    required this.testCount,
    required this.outsideCount,
    this.noRangeCount = 0,
    required this.latestDate,
  });

  bool get hasResults => testCount > 0;

  AreaFindings? area(String id) =>
      areas.where((a) => a.area.id == id).firstOrNull;

  /// What the viewer is told: area id → look. Areas with nothing linked are left out.
  Map<String, AreaState> get highlights => {
        for (final a in areas)
          if (a.state != AreaState.none) a.area.id: a.state
      };

  /// Areas that need a look first, then the rest in body order.
  List<AreaFindings> get sortedAreas {
    const order = [
      AreaState.attention,
      AreaState.related,
      AreaState.history,
      AreaState.info,
      AreaState.none,
    ];
    final list = [...areas];
    final index = {for (var i = 0; i < areas.length; i++) areas[i].area.id: i};
    list.sort((a, b) {
      final s = order.indexOf(a.state).compareTo(order.indexOf(b.state));
      return s != 0 ? s : index[a.area.id]!.compareTo(index[b.area.id]!);
    });
    return list;
  }
}

/// Lays out a member's latest results ([tests], from the summary) on the body for [sex].
///
/// A test goes on every area its catalog links name, if that area exists in this body.
/// Tests with no usable link (blood counts, custom tests, an area this app doesn't know
/// yet, or an area of the other body) go to the general groups, so nothing is hidden.
BodyMap buildBodyMap({
  required LabCatalog catalog,
  required List<LabTestSummary> tests,
  required String sex,
}) {
  final direct = <String, List<BodyFinding>>{};
  final related = <String, List<BodyFinding>>{};
  final general = <String, List<LabTestSummary>>{};

  for (final t in tests) {
    var placed = false;
    for (final link in catalog.byId(t.testId)?.body ?? const <BodyLink>[]) {
      final area = AnatomyAreas.byId(link.area);
      if (area == null || !area.inBody(sex)) continue;
      if (link.sex != null && link.sex != sex) continue;
      (link.isDirect ? direct : related)
          .putIfAbsent(area.id, () => [])
          .add(BodyFinding(t, link));
      placed = true;
    }
    if (!placed) general.putIfAbsent(t.category, () => []).add(t);
  }

  final categoryOrder = {
    for (var i = 0; i < catalog.categories.length; i++) catalog.categories[i]: i
  };
  final groups = [for (final e in general.entries) GeneralGroup(e.key, e.value)]
    ..sort((a, b) => (categoryOrder[a.category] ?? 999)
        .compareTo(categoryOrder[b.category] ?? 999));

  return BodyMap(
    sex: sex,
    areas: [
      for (final a in AnatomyAreas.all)
        if (a.inBody(sex))
          AreaFindings(
            area: a,
            direct: direct[a.id] ?? const [],
            related: related[a.id] ?? const [],
          ),
    ],
    general: groups,
    testCount: tests.length,
    outsideCount: tests.where((t) => t.latest.isFlagged).length,
    noRangeCount: tests.where((t) => t.latest.flag == null).length,
    latestDate: _latest(tests.map((t) => t.latest.takenOn)),
  );
}

DateTime? _latest(Iterable<DateTime> dates) {
  DateTime? best;
  for (final d in dates) {
    if (best == null || d.isAfter(best)) best = d;
  }
  return best;
}
