import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/models/lab_upload.dart';
import '../../../core/state/lab_upload_providers.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/hk_primary_button.dart';
import '../../../core/widgets/load_error_view.dart';

/// Password-protected PDFs: the password opens the file once and is not stored.
class UploadPasswordForm extends ConsumerStatefulWidget {
  final LabUpload upload;
  const UploadPasswordForm({super.key, required this.upload});

  @override
  ConsumerState<UploadPasswordForm> createState() => _UploadPasswordFormState();
}

class _UploadPasswordFormState extends ConsumerState<UploadPasswordForm> {
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    if (_password.text.isEmpty) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(labUploadActionsProvider)
          .unlock(widget.upload, _password.text);
    } catch (e) {
      if (mounted) showMessage(context, '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wrong = widget.upload.errorCode == 'wrong_password';
    return Center(
      child: HkCard(
        large: true,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: AppColors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock_outline_rounded,
                  size: 30,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'This PDF is password protected',
              style: AppTypography.detailTitle,
              textAlign: TextAlign.center,
            ),
            if ((widget.upload.errorMessage ?? '').isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                widget.upload.errorMessage!,
                textAlign: TextAlign.center,
                style: AppTypography.bodySecondary,
              ),
            ],
            const SizedBox(height: 20),
            TextField(
              controller: _password,
              obscureText: true,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'PDF password',
                errorText:
                    wrong ? 'Incorrect password — please try again' : null,
              ),
              onSubmitted: (_) => _open(),
            ),
            const SizedBox(height: 8),
            Text(
              'Used once to open the file, never stored.',
              style: AppTypography.caption,
            ),
            const SizedBox(height: 20),
            HkPrimaryButton(
              label: 'Unlock & Read PDF',
              loading: _busy,
              onPressed: _busy ? null : _open,
            ),
          ],
        ),
      ),
    );
  }
}
