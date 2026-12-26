import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/body/anatomy_areas.dart';
import '../../../core/body/anatomy_manifest.dart';
import '../../../core/body/body_findings.dart';
import '../../../core/models/member.dart';
import 'body_overview.dart';
import 'organ_detail_panel.dart';
import 'structure_detail_panel.dart';

/// Below the 3D body: the selected area, the selected part, or the overview.
class BodyInfoPane extends StatelessWidget {
  final String memberId;
  final Member? member;
  final String sex;
  final AsyncValue<BodyMap> map;
  final DateTime? asOf;
  final String? area;
  final AnatomyStructure? structure;
  final ValueChanged<DateTime?> onAsOf;
  final ValueChanged<String> onArea;
  final VoidCallback onClose;

  const BodyInfoPane({
    super.key,
    required this.memberId,
    required this.member,
    required this.sex,
    required this.map,
    required this.asOf,
    required this.area,
    required this.structure,
    required this.onAsOf,
    required this.onArea,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final selected = area == null ? null : AnatomyAreas.byId(area!);
    if (selected != null) {
      return OrganDetailPanel(
        memberId: memberId,
        area: selected,
        sex: sex,
        map: map,
        asOf: asOf,
        onClose: onClose,
      );
    }
    if (structure != null) {
      return StructureDetailPanel(structure: structure!, onClose: onClose);
    }
    return BodyOverview(
      memberId: memberId,
      member: member,
      sex: sex,
      map: map,
      asOf: asOf,
      onAsOf: onAsOf,
      onArea: onArea,
    );
  }
}
