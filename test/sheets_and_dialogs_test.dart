// Every bottom sheet and dialog must fit (or scroll) on small phones and with large
// text: a sheet that can't scroll overflows ("BOTTOM OVERFLOWED BY 57 PIXELS").
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_keeper/app/theme/app_theme.dart';
import 'package:health_keeper/core/models/lab.dart';
import 'package:health_keeper/core/state/lab_providers.dart';
import 'package:health_keeper/core/widgets/hk_confirm_dialog.dart';
import 'package:health_keeper/features/auth/widgets/dev_sign_in_sheet.dart';
import 'package:health_keeper/features/auth/widgets/test_sign_in_sheet.dart';
import 'package:health_keeper/features/labs/widgets/add_lab_choice.dart';
import 'package:health_keeper/features/labs/widgets/custom_test_dialog.dart';
import 'package:health_keeper/features/labs/widgets/edit_result_sheet.dart';
import 'package:health_keeper/features/labs/widgets/suggest_test_dialog.dart';
import 'package:health_keeper/features/labs/widgets/test_picker_sheet.dart';

final _result = LabResultItem(
  id: 'r1',
  reportId: 'rep1',
  memberId: 'm1',
  testId: 'glucose_fasting',
  name: 'Fasting blood glucose',
  category: 'Diabetes',
  takenOn: DateTime(2023, 12, 2),
  value: 92.04,
  unit: 'mg/dL',
  decimals: 0,
  enteredValue: 92.04,
  enteredUnit: 'mg/dL',
  refLow: 70,
  refHigh: 100,
  flag: 'in_range',
  flagLabel: 'Within the range on your report',
  rangeSource: 'report',
  rangeSourceText: 'Range printed on your report',
  version: 1,
);

const _catalog = LabCatalog(categories: ['Diabetes'], tests: [
  LabTestDef(
    id: 'glucose_fasting',
    name: 'Fasting blood glucose',
    category: 'Diabetes',
    unit: 'mg/dL',
    decimals: 0,
    aliases: ['FBS', 'Fasting blood sugar'],
    altUnits: ['mmol/L'],
  ),
]);

/// A screen with one button that opens the sheet or dialog under test.
Widget _host(void Function(BuildContext, WidgetRef) open, double textScale) {
  return ProviderScope(
    overrides: [labCatalogProvider.overrideWith((_) async => _catalog)],
    child: MaterialApp(
      theme: AppTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Consumer(
        builder: (context, ref, _) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => open(context, ref),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  // A small phone, and one like a 6.7" Android phone with the system font at 135%.
  const sizes = [
    ('small', Size(320, 568), 1.3),
    ('large text', Size(360, 800), 1.35),
    ('largest text', Size(360, 800), 2.0),
  ];

  final cases = <(String, void Function(BuildContext, WidgetRef))>[
    ('Add lab results', (c, ref) => showAddLabChoice(c, ref, 'm1')),
    ('Edit lab result', (c, _) => showEditResultSheet(c, _result)),
    ('Test picker', (c, _) => showTestPicker(c)),
    ('Developer sign-in', (c, _) => showDevSignInSheet(c)),
    ('Test account sign-in', (c, _) => showTestSignInSheet(c)),
    ('Custom test', (c, _) => showCustomTestDialog(c, initialName: 'Anti CCP')),
    ('Suggest a test', (c, ref) => showSuggestTestDialog(c, ref)),
    (
      'Confirm dialog',
      (c, _) => showHkConfirmDialog(c,
          title: 'Remove Dr Anita Desai?',
          message:
              'Records keep the doctor’s name, but won’t be linked to this doctor any more.',
          confirmLabel: 'Remove',
          destructive: true,
          icon: Icons.person_remove_outlined),
    ),
  ];

  for (final (name, open) in cases) {
    testWidgets('$name fits or scrolls on small phones and with large text',
        (tester) async {
      addTearDown(tester.view.reset);
      for (final (label, size, scale) in sizes) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        await tester.pumpWidget(_host(open, scale));
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$name on $label');
        // Close it for the next size.
        await tester.pumpWidget(const SizedBox());
      }
    });
  }
}
