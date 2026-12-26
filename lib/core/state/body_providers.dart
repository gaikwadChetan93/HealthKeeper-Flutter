import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../body/anatomy_manifest.dart';
import '../body/body_findings.dart';
import '../models/member.dart';
import 'lab_providers.dart';

/// The bundled bodies' structures. Not personal; loaded once per app run.
final anatomyManifestProvider = FutureProvider<AnatomyManifest>((ref) async {
  final text = await rootBundle.loadString('assets/anatomy/manifest.json');
  return AnatomyManifest.fromJson(jsonDecode(text) as Map<String, dynamic>);
});

/// The body picked for a member whose sex isn't recorded as male or female.
/// Kept in memory for this app run only.
final bodySexChoiceProvider =
    StateProvider.family<String?, String>((ref, memberId) => null);

/// The body to show: the member's recorded sex, else their pick, else female.
String bodySexFor(Member? member, String? choice) =>
    switch (member?.sex) {
      'male' => 'male',
      'female' => 'female',
      _ => null
    } ??
    choice ??
    'female';

/// Whether the person can pick the body (their sex isn't recorded as male or female).
bool canPickBody(Member? member) =>
    member?.sex != 'male' && member?.sex != 'female';

typedef BodyMapKey = ({String memberId, DateTime? asOf, String sex});

/// A member's results laid out on a body; reloads when results change
/// (it watches [labSummaryAsOfProvider], which lab saves invalidate).
final bodyMapProvider =
    FutureProvider.autoDispose.family<BodyMap, BodyMapKey>((ref, key) async {
  final catalog = await ref.watch(labCatalogProvider.future);
  final tests = await ref.watch(
      labSummaryAsOfProvider((memberId: key.memberId, asOf: key.asOf)).future);
  return buildBodyMap(catalog: catalog, tests: tests, sex: key.sex);
});
