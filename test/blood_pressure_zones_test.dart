// Blood pressure follows the 2024 ESC categories: non-elevated <120/<70, elevated
// 120–139 or 70–89, hypertension ≥140 or ≥90; a reading takes the higher category.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_keeper/app/theme/app_theme.dart';
import 'package:health_keeper/core/models/health_zone_definitions.dart';
import 'package:health_keeper/features/vitals/widgets/health_zone_badge.dart';

void main() {
  const sys = HealthZoneDefinitions.bloodPressureSystolic;
  const dia = HealthZoneDefinitions.bloodPressureDiastolic;

  test('each number on its own', () {
    expect(sys.getZoneForValue(118).label, 'Normal');
    expect(sys.getZoneForValue(120).label, 'Elevated');
    expect(sys.getZoneForValue(139).label, 'Elevated');
    expect(sys.getZoneForValue(140).label, 'High');
    expect(sys.getZoneForValue(85).label, 'Low');
    expect(dia.getZoneForValue(65).label, 'Normal');
    expect(dia.getZoneForValue(70).label, 'Elevated');
    expect(dia.getZoneForValue(89).label, 'Elevated');
    expect(dia.getZoneForValue(90).label, 'High');
    expect(dia.getZoneForValue(55).label, 'Low');
    expect(sys.description, contains('ESC'));
  });

  Future<String> badge(WidgetTester tester, double s, double d) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: HealthZoneBadge(
            zones: sys, value: s, secondaryZones: dia, secondaryValue: d),
      ),
    ));
    return tester.widget<Text>(find.byType(Text)).data!;
  }

  testWidgets('a reading takes the higher of its two categories', (tester) async {
    expect(await badge(tester, 115, 65), 'Normal');
    expect(await badge(tester, 120, 80), 'Elevated');
    expect(await badge(tester, 115, 75), 'Elevated'); // diastolic alone raises it
    expect(await badge(tester, 125, 92), 'High');
    expect(await badge(tester, 145, 75), 'High');
  });
}
