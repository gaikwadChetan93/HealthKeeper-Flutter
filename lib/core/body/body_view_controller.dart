import 'package:flutter/widgets.dart';

import 'anatomy_areas.dart';
import 'anatomy_manifest.dart';
import 'body_bridge.dart';
import 'body_findings.dart';

export 'body_bridge.dart';

/// Which parts of the body are drawn. Sent to the viewer as
/// `{systems, organCategories, extraKeys}` (see tool/anatomy/viewer/logic.mjs isVisible).
class BodyLayers {
  /// skin | skeleton | muscles | organs | vessels | nerves
  final Set<String> systems;

  /// Organ groups to show ("Digestive", ...); null shows them all.
  final Set<String>? organCategories;

  /// Structures shown even when their system is hidden (the heart's main vessels).
  final Set<String> extraKeys;

  const BodyLayers({
    required this.systems,
    this.organCategories,
    this.extraKeys = const {},
  });

  static const systemNames = {
    'skin': 'Skin',
    'skeleton': 'Skeleton',
    'muscles': 'Muscles',
    'organs': 'Organs',
    'vessels': 'Blood vessels',
    'nerves': 'Nerves',
  };

  /// The default: organs inside a see-through body, with the heart's main vessels.
  static const organs = BodyLayers(
    systems: {'skin', 'organs'},
    extraKeys: {
      'aorta',
      'coronary_arteries',
      'vena_cava_superior',
      'vena_cava_inferior',
      'pulmonary_vessels',
    },
  );
  static const skeleton = BodyLayers(systems: {'skin', 'skeleton'});
  static const muscles = BodyLayers(systems: {'muscles'});
  static const heartVessels =
      BodyLayers(systems: {'skin', 'vessels'}, extraKeys: {'heart'});
  static const nerves = BodyLayers(
    systems: {'skin', 'nerves'},
    extraKeys: {'brain', 'brainstem', 'cerebellum'},
  );
  static const skin = BodyLayers(systems: {'skin'});

  static const presets = <String, BodyLayers>{
    'Organs': organs,
    'Skeleton': skeleton,
    'Muscles': muscles,
    'Heart & vessels': heartVessels,
    'Nerves': nerves,
    'Skin': skin,
  };

  BodyLayers withSystem(String system, bool on) => BodyLayers(
        systems: on ? {...systems, system} : ({...systems}..remove(system)),
        organCategories: organCategories,
        extraKeys: extraKeys,
      );

  /// Shows or hides one organ group; [all] is every group the body has.
  BodyLayers withOrganCategory(String category, bool on, List<String> all) {
    final current = organCategories ?? all.toSet();
    final next = on ? {...current, category} : ({...current}..remove(category));
    return BodyLayers(
      systems: systems,
      organCategories: next.length == all.length ? null : next,
      extraKeys: extraKeys,
    );
  }

  bool showsOrganCategory(String category) =>
      systems.contains('organs') &&
      (organCategories == null || organCategories!.contains(category));

  Map<String, dynamic> toJson() => {
        'systems': [...systems],
        'organCategories': organCategories?.toList(),
        'extraKeys': [...extraKeys],
      };

  @override
  bool operator ==(Object other) =>
      other is BodyLayers &&
      _sameSet(systems, other.systems) &&
      _sameSet(extraKeys, other.extraKeys) &&
      (organCategories == null) == (other.organCategories == null) &&
      (organCategories == null ||
          _sameSet(organCategories!, other.organCategories!));

  @override
  int get hashCode => Object.hash(Object.hashAllUnordered(systems),
      Object.hashAllUnordered(extraKeys), organCategories?.length);

  static bool _sameSet(Set<String> a, Set<String> b) =>
      a.length == b.length && a.containsAll(b);
}

// ─── The renderer ───────────────────────────────────────────────

/// The 3D body, behind an interface so the screen doesn't depend on how it is drawn
/// (a WebView with three.js today) and tests can use a fake.
abstract class BodyViewController {
  /// Messages from the viewer.
  Stream<BodyEvent> get events;

  Widget buildView(BuildContext context);

  /// Loads a body and tells the viewer which structures make up each area.
  Future<void> load(AnatomyModel model);

  Future<void> setLayers(BodyLayers layers);
  Future<void> setXray(bool on);
  Future<void> setHighlights(Map<String, AreaState> states);

  /// Moves the camera to an area (or one structure) and fades the rest.
  Future<void> focus({String? area, String? key});
  Future<void> clearFocus();
  Future<void> setView(BodyView view);
  Future<void> reset();

  /// > 1 zooms in, < 1 zooms out.
  Future<void> zoom(double factor);

  /// Stops drawing while the app is in the background.
  Future<void> pause();
  Future<void> resume();

  /// For tests: what the viewer shows now, as JSON (anatomy and camera only).
  Future<String?> debugState();

  void dispose();
}
