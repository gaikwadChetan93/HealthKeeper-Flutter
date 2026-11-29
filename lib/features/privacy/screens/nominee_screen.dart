import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_dimens.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/state/privacy_providers.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../../core/widgets/standard_app_header.dart';

/// Name someone to exercise your rights over your data if you die or can't act yourself
/// (DPDP Act). They can then ask us to show, export or delete your data on your behalf.
class NomineeScreen extends ConsumerStatefulWidget {
  const NomineeScreen({super.key});

  @override
  ConsumerState<NomineeScreen> createState() => _NomineeScreenState();
}

class _NomineeScreenState extends ConsumerState<NomineeScreen> {
  final _name = TextEditingController();
  final _relation = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  bool _filled = false;
  bool _saving = false;
  Map<String, String> _errors = {};

  @override
  void dispose() {
    for (final c in [_name, _relation, _email, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(Nominee? n) {
    if (_filled) return;
    _filled = true;
    _name.text = n?.name ?? '';
    _relation.text = n?.relation ?? '';
    _email.text = n?.email ?? '';
    _phone.text = n?.phone ?? '';
  }

  Future<void> _save() async {
    final errors = {
      if (_name.text.trim().isEmpty) 'name': 'Name is required',
      if (_relation.text.trim().isEmpty) 'relation': 'Relation is required',
      if (_email.text.trim().isEmpty && _phone.text.trim().isEmpty)
        'email': 'Give an email or a phone number',
    };
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;
    setState(() => _saving = true);
    try {
      await ref.read(privacyActionsProvider).saveNominee((
        name: _name.text,
        relation: _relation.text,
        email: _email.text,
        phone: _phone.text,
      ));
      if (mounted) {
        showMessage(context, 'Nominee saved');
        context.pop();
      }
    } on ApiException catch (e) {
      setState(
          () => _errors = e.fields.isEmpty ? {'name': e.message} : e.fields);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _remove() async {
    setState(() => _saving = true);
    try {
      await ref.read(privacyActionsProvider).removeNominee();
      if (mounted) {
        showMessage(context, 'Nominee removed');
        context.pop();
      }
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nominee = ref.watch(nomineeProvider);
    InputDecoration dec(String label, String key, {String? hint}) =>
        InputDecoration(
            labelText: label, hintText: hint, errorText: _errors[key]);
    // A field's error goes as soon as it's typed in.
    void clear(String key) {
      if (_errors.containsKey(key)) {
        setState(() => _errors = {..._errors}..remove(key));
      }
    }

    return Scaffold(
      body: Column(children: [
        StandardAppHeader(title: 'Nominee', onBack: () => context.pop()),
        Expanded(
          child: nominee.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => LoadErrorView(
                error: e, onRetry: () => ref.invalidate(nomineeProvider)),
            data: (n) {
              _fill(n);
              return ListView(
                padding: const EdgeInsets.all(AppDimens.spacingL),
                children: [
                  Text(
                    'Name someone you trust to act for you if you die or can’t act yourself. '
                    'They can ask us to show, export or delete your data. They get no access '
                    'to your records unless they ask us and we confirm who they are.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppDimens.spacingL),
                  TextField(
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (_) => clear('name'),
                      decoration: dec('Full name *', 'name')),
                  const SizedBox(height: AppDimens.spacingM),
                  TextField(
                      controller: _relation,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (_) => clear('relation'),
                      decoration: dec('Relation to you *', 'relation',
                          hint: 'e.g. spouse, brother')),
                  const SizedBox(height: AppDimens.spacingM),
                  TextField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      onChanged: (_) => clear('email'),
                      decoration: dec('Email', 'email')),
                  const SizedBox(height: AppDimens.spacingM),
                  TextField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      onChanged: (_) {
                        clear('phone');
                        clear('email'); // "an email or a phone number"
                      },
                      decoration: dec('Phone', 'phone')),
                  const SizedBox(height: AppDimens.spacingXL),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(_saving ? 'Saving…' : 'Save nominee'),
                  ),
                  if (n != null)
                    TextButton(
                      onPressed: _saving ? null : _remove,
                      style: TextButton.styleFrom(
                          foregroundColor: theme.colorScheme.error),
                      child: const Text('Remove nominee'),
                    ),
                ],
              );
            },
          ),
        ),
      ]),
    );
  }
}
