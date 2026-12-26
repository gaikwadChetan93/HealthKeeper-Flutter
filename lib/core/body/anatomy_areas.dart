import 'anatomy_manifest.dart';

/// Camera directions the viewer knows. Left and right are the person's own sides.
enum BodyView { front, back, left, right }

/// How the app shows one body area that lab tests can be linked with (the link itself
/// comes from the server's catalog). The ids match the catalog's `body_areas`.
class AnatomyArea {
  final String id;
  final String label;

  /// The structures drawn for this area; keys missing from a body are skipped.
  final List<String> structures;

  /// Instead of [structures]: every structure of this system ('skeleton', 'muscles').
  final String? wholeSystem;

  /// The side it is best seen from when focused.
  final BodyView view;

  /// Only in one body ('male' or 'female').
  final String? sex;

  /// What it does, in plain words. The same for everyone; never about a result.
  final String about;

  const AnatomyArea({
    required this.id,
    required this.label,
    required this.about,
    this.structures = const [],
    this.wholeSystem,
    this.view = BodyView.front,
    this.sex,
  });

  bool inBody(String bodySex) => sex == null || sex == bodySex;

  /// The structure keys of this area in [model].
  List<String> keysIn(AnatomyModel model) {
    if (!inBody(model.sex)) return const [];
    if (wholeSystem != null) {
      return model.keysOfSystem(wholeSystem!, except: const {'teeth'});
    }
    return [
      for (final k in structures)
        if (model.has(k)) k
    ];
  }
}

/// Every area the app can show on the body. Clinical wording to be reviewed with the catalog.
class AnatomyAreas {
  AnatomyAreas._();

  static const all = <AnatomyArea>[
    AnatomyArea(
      id: 'liver',
      label: 'Liver',
      structures: ['liver'],
      about:
          'The liver clears waste and medicines from the blood, makes bile to '
          'help digest fat, stores energy and makes proteins such as albumin.',
    ),
    AnatomyArea(
      id: 'gallbladder',
      label: 'Gallbladder & bile ducts',
      structures: ['gallbladder'],
      about:
          'The gallbladder stores bile made by the liver and squeezes it into '
          'the gut after meals. The bile ducts carry it there.',
    ),
    AnatomyArea(
      id: 'pancreas',
      label: 'Pancreas',
      structures: ['pancreas'],
      about:
          'The pancreas makes enzymes that digest food, and hormones such as '
          'insulin that control blood sugar.',
    ),
    AnatomyArea(
      id: 'kidneys',
      label: 'Kidneys',
      structures: ['kidney_l', 'kidney_r'],
      view: BodyView.back,
      about:
          'The kidneys filter the blood, remove waste and extra water as urine, '
          'and help keep salts and blood pressure in balance.',
    ),
    AnatomyArea(
      id: 'thyroid',
      label: 'Thyroid',
      structures: ['thyroid'],
      about:
          'The thyroid, at the front of the neck, makes hormones that set how '
          'fast the body uses energy.',
    ),
    AnatomyArea(
      id: 'pituitary',
      label: 'Pituitary gland',
      structures: ['pituitary'],
      view: BodyView.left,
      about: 'The pituitary, a pea-sized gland under the brain, sends hormone '
          'signals that steer other glands such as the thyroid, the adrenal '
          'glands and the ovaries or testes.',
    ),
    AnatomyArea(
      id: 'adrenals',
      label: 'Adrenal glands',
      structures: ['adrenal_l', 'adrenal_r'],
      view: BodyView.back,
      about: 'The adrenal glands sit on top of the kidneys. They make hormones '
          'such as cortisol and adrenaline that help the body respond to stress.',
    ),
    AnatomyArea(
      id: 'heart_vessels',
      label: 'Heart & blood vessels',
      structures: ['heart', 'aorta', 'coronary_arteries'],
      about: 'The heart pumps blood through the arteries to every part of the '
          'body, and the veins bring it back.',
    ),
    AnatomyArea(
      id: 'bones',
      label: 'Bones',
      wholeSystem: 'skeleton',
      about:
          'Bones hold the body up, protect the organs and store minerals such '
          'as calcium and phosphorus.',
    ),
    AnatomyArea(
      id: 'muscles',
      label: 'Muscles',
      wholeSystem: 'muscles',
      about: 'Muscles move the body, hold its posture and make heat.',
    ),
    AnatomyArea(
      id: 'prostate',
      label: 'Prostate',
      structures: ['prostate'],
      view: BodyView.left,
      sex: 'male',
      about:
          'The prostate is a small gland below the bladder that makes part of '
          'the fluid in semen.',
    ),
    AnatomyArea(
      id: 'ovaries',
      label: 'Ovaries',
      structures: ['ovary_l', 'ovary_r'],
      sex: 'female',
      about: 'The ovaries hold eggs and make hormones such as estrogen and '
          'progesterone.',
    ),
    AnatomyArea(
      id: 'male_reproductive',
      label: 'Testes',
      structures: ['reproductive'],
      sex: 'male',
      about: 'The testes make sperm and the hormone testosterone.',
    ),
  ];

  static AnatomyArea? byId(String id) =>
      all.where((a) => a.id == id).firstOrNull;

  /// Areas in a body, each with its structures there: what the viewer is told.
  static Map<String, List<String>> meshesFor(AnatomyModel model) => {
        for (final a in all)
          if (a.keysIn(model).isNotEmpty) a.id: a.keysIn(model)
      };

  static Map<String, String> viewsFor(AnatomyModel model) => {
        for (final a in all)
          if (a.inBody(model.sex) && a.view != BodyView.front) a.id: a.view.name
      };

  /// The area a structure belongs to in [model], if any.
  static AnatomyArea? ofStructure(AnatomyModel model, String key) {
    for (final a in all) {
      if (a.keysIn(model).contains(key)) return a;
    }
    return null;
  }

  /// About a part that no area covers, for exploring the body: its own note, else its system's.
  static String aboutStructure(AnatomyStructure s) =>
      _structureNotes[s.key.replaceAll(RegExp(r'_(l|r)$'), '')] ??
      _systemNotes[s.category] ??
      'Part of the ${s.category.toLowerCase()} system.';

  static const _structureNotes = {
    'lung':
        'The lungs take oxygen into the blood and breathe out carbon dioxide.',
    'stomach': 'The stomach holds food and mixes it with acid and enzymes to '
        'start digesting it.',
    'small_intestine': 'The small intestine digests food and takes most of its '
        'nutrients into the blood.',
    'colon': 'The large intestine takes water back from what is left of food '
        'and forms stool.',
    'esophagus': 'The esophagus carries food and drink from the throat to the '
        'stomach.',
    'brain': 'The brain controls movement, the senses, thinking, memory and '
        'many automatic body functions.',
    'spleen': 'The spleen filters the blood, removes old red blood cells and '
        'helps fight infection.',
    'bladder': 'The bladder stores urine from the kidneys until it is passed.',
    'thymus': 'The thymus helps train white blood cells, mostly in childhood.',
    'trachea': 'The windpipe carries air between the throat and the lungs.',
    'skin': 'The skin protects the body, helps control its temperature and '
        'senses touch.',
    'uterus': 'The uterus is where a baby grows during pregnancy.',
    'breast': 'The breasts contain glands that can make milk.',
  };

  static const _systemNotes = {
    'Digestive': 'Part of the digestive system, which breaks down food and '
        'takes in nutrients.',
    'Respiratory': 'Part of the respiratory system, which brings air to the '
        'lungs.',
    'Cardiovascular': 'Part of the heart and blood vessels, which carry blood '
        'around the body.',
    'Renal / Urinary': 'Part of the urinary system, which makes and removes '
        'urine.',
    'Endocrine': 'Part of the endocrine system: glands that make hormones.',
    'Neurological': 'Part of the nervous system, which carries signals between '
        'the brain and the body.',
    'Reproductive': 'Part of the reproductive system.',
    'Immune / Lymphatic': 'Part of the immune system, which protects the body '
        'from infection.',
    'Musculoskeletal': 'Part of the bones and muscles that hold up and move '
        'the body.',
    'Eye / Sensory': 'Part of the senses.',
    'Oral / ENT': 'Part of the mouth and throat.',
  };
}
