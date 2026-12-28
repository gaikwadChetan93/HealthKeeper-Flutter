// The test-account sheet asks for both fields, hides the password and returns
// what was typed.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_keeper/features/auth/widgets/test_sign_in_sheet.dart';

void main() {
  testWidgets('needs both fields, then returns them', (tester) async {
    TestSignIn? result;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (c) => TextButton(
          onPressed: () async => result = await showTestSignInSheet(c),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(find.text('Enter the username'), findsOneWidget);
    expect(find.text('Enter the password'), findsOneWidget);

    final fields = find.byType(EditableText);
    expect(tester.widget<EditableText>(fields.at(1)).obscureText, isTrue);
    await tester.enterText(fields.at(0), ' test1 ');
    await tester.enterText(fields.at(1), 'made up password');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(result, (username: 'test1', password: 'made up password'));
  });
}
