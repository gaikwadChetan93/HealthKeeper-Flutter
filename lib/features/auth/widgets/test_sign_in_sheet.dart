import 'package:flutter/material.dart';

import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/hk_primary_button.dart';

typedef TestSignIn = ({String username, String password});

/// Test builds only: the username and password of one of the server's test
/// accounts, used instead of Google.
Future<TestSignIn?> showTestSignInSheet(BuildContext context) {
  return showModalBottomSheet<TestSignIn>(
    context: context,
    isScrollControlled: true,
    builder: (c) => const _TestSignInSheet(),
  );
}

class _TestSignInSheet extends StatefulWidget {
  const _TestSignInSheet();

  @override
  State<_TestSignInSheet> createState() => _TestSignInSheetState();
}

class _TestSignInSheetState extends State<_TestSignInSheet> {
  String _username = '';
  String _password = '';
  bool _showErrors = false;

  void _submit() {
    final username = _username.trim();
    if (username.isEmpty || _password.isEmpty) {
      setState(() => _showErrors = true);
      return;
    }
    Navigator.pop(context, (username: username, password: _password));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          8,
          24,
          24 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Test account sign-in', style: AppTypography.detailTitle),
            Text(
              'Shared accounts for testing. Use made-up data only.',
              style: AppTypography.caption,
            ),
            const SizedBox(height: 18),
            AppTextField(
              label: 'Username',
              placeholder: 'test1',
              autocorrect: false,
              errorText: _showErrors && _username.trim().isEmpty
                  ? 'Enter the username'
                  : null,
              onChanged: (v) => _username = v,
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Password',
              obscureText: true,
              errorText: _showErrors && _password.isEmpty
                  ? 'Enter the password'
                  : null,
              onChanged: (v) => _password = v,
            ),
            const SizedBox(height: 20),
            HkPrimaryButton(label: 'Sign in', onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
