import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/hk_primary_button.dart';

typedef DevSignIn = ({String email, String name});

/// Debug builds only: pick a test account on the local backend.
Future<DevSignIn?> showDevSignInSheet(BuildContext context) {
  return showModalBottomSheet<DevSignIn>(
    context: context,
    isScrollControlled: true,
    builder: (c) => const _DevSignInSheet(),
  );
}

class _DevSignInSheet extends StatefulWidget {
  const _DevSignInSheet();

  @override
  State<_DevSignInSheet> createState() => _DevSignInSheetState();
}

class _DevSignInSheetState extends State<_DevSignInSheet> {
  String _email = 'tester@example.com';
  String _name = 'Test User';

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
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.terminal_rounded,
                    size: 20,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Developer sign-in',
                          style: AppTypography.detailTitle),
                      Text(
                        'Local backend only (HK_ENV=local)',
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            AppTextField(
              label: 'Email',
              value: _email,
              keyboardType: TextInputType.emailAddress,
              onChanged: (v) => _email = v,
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Name',
              value: _name,
              onChanged: (v) => _name = v,
            ),
            const SizedBox(height: 20),
            HkPrimaryButton(
              label: 'Sign in',
              onPressed: () => Navigator.pop(
                context,
                (email: _email.trim(), name: _name.trim()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
