import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/models/lab.dart';
import '../../../core/state/lab_providers.dart';
import 'custom_test_dialog.dart';
import 'suggest_test_dialog.dart';

/// Search the test list by name or by what labs print (e.g. "SGPT", "FBS").
Future<LabTestDef?> showTestPicker(
  BuildContext context, {
  Set<String> exclude = const {},
}) {
  return showModalBottomSheet<LabTestDef>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.9,
      child: _TestPicker(exclude: exclude),
    ),
  );
}

class _TestPicker extends ConsumerStatefulWidget {
  final Set<String> exclude;
  const _TestPicker({required this.exclude});

  @override
  ConsumerState<_TestPicker> createState() => _TestPickerState();
}

class _TestPickerState extends ConsumerState<_TestPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(labCatalogProvider);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Select a Lab Test', style: AppTypography.detailTitle),
              const SizedBox(height: 10),
              TextField(
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search tests, e.g. HbA1c, SGPT, TSH',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: catalog.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('$e')),
            data: (c) {
              final tests = c.tests
                  .where(
                    (t) => !widget.exclude.contains(t.id) && t.matches(_query),
                  )
                  .toList();
              final rows = <Widget>[];
              for (final cat in c.categories) {
                final inCat = tests.where((t) => t.category == cat).toList();
                if (inCat.isEmpty) continue;
                rows.add(
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                    child: Text(
                      cat.toUpperCase(),
                      style: AppTypography.eyebrow.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                );
                for (final t in inCat) {
                  rows.add(
                    ListTile(
                      dense: true,
                      title: Text(t.name, style: AppTypography.cardTitle),
                      subtitle: t.aliases.isEmpty
                          ? null
                          : Text(
                              t.aliases.take(3).join(' · '),
                              maxLines: 1,
                              style: AppTypography.caption,
                            ),
                      trailing: Text(t.unit, style: AppTypography.captionSmall),
                      onTap: () => Navigator.pop(context, t),
                    ),
                  );
                }
              }
              rows.add(
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text(
                    'CAN’T FIND YOUR TEST?',
                    style: AppTypography.eyebrow.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              );
              rows.add(
                ListTile(
                  leading: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    _query.trim().length < 2
                        ? 'Add it under your own name'
                        : 'Add “${_query.trim()}” as your own test',
                    style: AppTypography.cardTitle,
                  ),
                  subtitle: Text(
                    'Saved as you type it, with any unit',
                    style: AppTypography.caption,
                  ),
                  onTap: () async {
                    final test = await showCustomTestDialog(
                      context,
                      initialName: _query,
                    );
                    if (test != null && context.mounted) {
                      Navigator.pop(context, test);
                    }
                  },
                ),
              );
              rows.add(
                ListTile(
                  leading: const Icon(
                    Icons.add_comment_outlined,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    'Suggest it to us',
                    style: AppTypography.cardTitle,
                  ),
                  subtitle: Text(
                    'We review suggestions and add them to the list',
                    style: AppTypography.caption,
                  ),
                  onTap: () =>
                      showSuggestTestDialog(context, ref, initialName: _query),
                ),
              );
              return ListView(children: rows);
            },
          ),
        ),
      ],
    );
  }
}
