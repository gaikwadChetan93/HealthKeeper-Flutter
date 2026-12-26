import 'dart:convert';

/// The bundled 3D bodies: which structures each one has (assets/anatomy/manifest.json,
/// written by tool/anatomy/build_models.mjs). Anatomy only, no personal data.
class AnatomyStructure {
  final String key;
  final String label;

  /// skin | skeleton | muscles | organs | vessels | nerves
  final String system;

  /// Body system it belongs to, e.g. "Digestive", "Renal / Urinary".
  final String category;
  final List<double> center;
  final double radius;

  const AnatomyStructure({
    required this.key,
    required this.label,
    required this.system,
    required this.category,
    this.center = const [0, 0, 0],
    this.radius = 0,
  });

  factory AnatomyStructure.fromJson(Map<String, dynamic> j) => AnatomyStructure(
        key: j['key'] as String,
        label: j['label'] as String,
        system: j['system'] as String,
        category: j['category'] as String? ?? '',
        center: [
          for (final v in (j['center'] as List? ?? const [0, 0, 0]))
            (v as num).toDouble()
        ],
        radius: (j['radius'] as num?)?.toDouble() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'key': key,
        'label': label,
        'system': system,
        'category': category,
        'center': center,
        'radius': radius,
      };
}

/// One body: its GLB file and structures.
class AnatomyModel {
  final String sex;
  final String file;
  final int bytes;
  final List<AnatomyStructure> structures;

  const AnatomyModel({
    required this.sex,
    required this.file,
    required this.bytes,
    required this.structures,
  });

  String get assetPath => 'assets/anatomy/$file';

  AnatomyStructure? byKey(String key) =>
      structures.where((s) => s.key == key).firstOrNull;

  bool has(String key) => structures.any((s) => s.key == key);

  List<String> keysOfSystem(String system, {Set<String> except = const {}}) => [
        for (final s in structures)
          if (s.system == system && !except.contains(s.key)) s.key
      ];

  /// Organ groups ("Digestive", "Endocrine", ...) in the order they first appear.
  List<String> get organCategories => [
        ...{
          for (final s in structures)
            if (s.system == 'organs') s.category
        }
      ];

  /// What the viewer needs to know about each structure, as a JSON string.
  String structuresJson() =>
      jsonEncode([for (final s in structures) s.toJson()]);
}

class AnatomyManifest {
  final Map<String, AnatomyModel> models;

  const AnatomyManifest(this.models);

  /// The body for [sex] ('male' or 'female').
  AnatomyModel model(String sex) => models[sex] ?? models.values.first;

  factory AnatomyManifest.fromJson(Map<String, dynamic> j) {
    final models = j['models'] as Map<String, dynamic>;
    return AnatomyManifest({
      for (final e in models.entries)
        e.key: AnatomyModel(
          sex: e.key,
          file: (e.value as Map)['file'] as String,
          bytes: ((e.value as Map)['bytes'] as num).toInt(),
          structures: [
            for (final s in (e.value as Map)['structures'] as List)
              AnatomyStructure.fromJson(s as Map<String, dynamic>)
          ],
        ),
    });
  }
}
