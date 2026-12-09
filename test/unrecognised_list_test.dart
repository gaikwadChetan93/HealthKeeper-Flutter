// The "lines we didn't recognise" list after an upload: each line keeps its own
// row with Suggest and Add, without overflowing on small phones or large text.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_keeper/app/theme/app_theme.dart';
import 'package:health_keeper/core/models/lab_upload.dart';
import 'package:health_keeper/features/labs/widgets/review_notices.dart';

const _rows = [
  UnrecognisedRow(printedName: 'Delta Bilirubin', value: 0.2, unit: 'mg/dL'),
  UnrecognisedRow(printedName: 'HBsAg', value: 0.29, unit: 'S/Co'),
  UnrecognisedRow(printedName: 'Hb A', value: 84.4, unit: '%'),
  UnrecognisedRow(printedName: 'Foetal Hb', value: 0.3, unit: '%'),
];

void main() {
  for (final (size, scale) in const [
    (Size(320, 568), 1.3),
    (Size(360, 800), 1.35),
    (Size(360, 800), 2.0),
  ]) {
    testWidgets('fits at ${size.width.toInt()} wide, text x$scale',
        (tester) async {
      addTearDown(tester.view.reset);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          home: MediaQuery(
            data: MediaQueryData(
                size: size, textScaler: TextScaler.linear(scale)),
            child: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: UnrecognisedList(
                    lines: const [], rows: _rows, onAdd: (_) {}),
              ),
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Suggest'), findsNWidgets(4));
      expect(find.text('Add'), findsNWidgets(4));

      // Rows don't touch: each Add button sits clearly below the one above.
      for (var i = 1; i < _rows.length; i++) {
        final above = tester.getRect(find.text('Add').at(i - 1));
        final below = tester.getRect(find.text('Add').at(i));
        expect(below.top - above.bottom, greaterThan(12));
      }
    });
  }
}
