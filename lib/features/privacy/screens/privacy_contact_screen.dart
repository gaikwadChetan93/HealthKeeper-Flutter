import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/app_dimens.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/state/privacy_providers.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../../core/widgets/standard_app_header.dart';

/// Questions, complaints and requests about your data (DPDP grievance redress, GDPR and
/// US rights). We answer within 30 days; your requests and their status are listed below.
class PrivacyContactScreen extends ConsumerStatefulWidget {
  const PrivacyContactScreen({super.key});

  @override
  ConsumerState<PrivacyContactScreen> createState() =>
      _PrivacyContactScreenState();
}

class _PrivacyContactScreenState extends ConsumerState<PrivacyContactScreen> {
  static const _topics = {
    'question': 'A question about my data',
    'correction': 'Something about me is wrong',
    'complaint': 'A complaint',
    'other': 'Something else',
  };

  String _topic = 'question';
  final _message = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_message.text.trim().length < 5) {
      setState(() => _error = 'Tell us a little more');
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref.read(privacyActionsProvider).sendRequest(_topic, _message.text);
      _message.clear();
      if (mounted) showMessage(context, 'Sent. We’ll answer within 30 days.');
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final notice = ref.watch(privacyNoticeProvider).valueOrNull;
    final requests = ref.watch(privacyRequestsProvider);

    return Scaffold(
      body: Column(children: [
        StandardAppHeader(
            title: 'Contact Us About Privacy', onBack: () => context.pop()),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppDimens.spacingL),
            children: [
              Text(
                'Ask a question, tell us something is wrong, or make a complaint about how '
                'your data is handled. We answer within 30 days.',
                style: theme.textTheme.bodyMedium,
              ),
              if (notice != null &&
                  (notice.grievanceOfficer != null ||
                      notice.contactEmail != null)) ...[
                const SizedBox(height: AppDimens.spacingS),
                Text(
                  [
                    if (notice.grievanceOfficer != null)
                      'Grievance officer: ${notice.grievanceOfficer}',
                    if (notice.contactEmail != null)
                      'Email: ${notice.contactEmail}',
                  ].join(' · '),
                  style: muted,
                ),
              ],
              const SizedBox(height: AppDimens.spacingL),
              DropdownButtonFormField<String>(
                initialValue: _topic,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'About'),
                items: [
                  for (final e in _topics.entries)
                    DropdownMenuItem(
                        value: e.key,
                        child: Text(e.value, overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (v) => setState(() => _topic = v ?? 'question'),
              ),
              const SizedBox(height: AppDimens.spacingM),
              TextField(
                controller: _message,
                minLines: 4,
                maxLines: 8,
                maxLength: 2000,
                decoration: InputDecoration(
                    labelText: 'Your message',
                    alignLabelWithHint: true,
                    errorText: _error),
              ),
              FilledButton(
                onPressed: _sending ? null : _send,
                child: Text(_sending ? 'Sending…' : 'Send'),
              ),
              const SizedBox(height: AppDimens.spacingXL),
              Text('Your requests', style: theme.textTheme.titleSmall),
              const SizedBox(height: AppDimens.spacingS),
              requests.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => LoadErrorView(
                    error: e,
                    onRetry: () => ref.invalidate(privacyRequestsProvider)),
                data: (list) => list.isEmpty
                    ? Text('None yet.', style: muted)
                    : Column(children: [
                        for (final r in list)
                          Card(
                            child: ListTile(
                              title: Text(_topics[r.topic] ?? r.topic),
                              subtitle: Text('${r.message}\n'
                                  '${r.response != null ? 'Our answer: ${r.response}\n' : ''}'
                                  'Sent ${DateFormat('d MMM yyyy').format(r.createdAt)}'
                                  '${r.status == 'open' ? ' · answer by ${DateFormat('d MMM').format(r.dueAt)}' : ''}'),
                              isThreeLine: true,
                              trailing: Chip(
                                visualDensity: VisualDensity.compact,
                                label: Text(r.status == 'open'
                                    ? 'Open'
                                    : r.status == 'answered'
                                        ? 'Answered'
                                        : 'Closed'),
                              ),
                            ),
                          ),
                      ]),
              ),
            ],
          ),
        ),
      ]),
    );
  }
}
