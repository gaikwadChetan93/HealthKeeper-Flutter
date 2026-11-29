import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/route_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/config/module_registry.dart';
import '../../../core/records/record_format.dart';
import '../../../core/state/api_providers.dart';
import '../../../core/widgets/active_member_bar.dart';
import '../../../core/widgets/animated_fab.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/generic_record_card.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../core/widgets/standard_app_header.dart';
import '../../vitals/config/vital_chart_config.dart';

class GenericListScreen extends ConsumerStatefulWidget {
  final String moduleKey;
  final String memberId;

  const GenericListScreen({
    super.key,
    required this.moduleKey,
    required this.memberId,
  });

  @override
  ConsumerState<GenericListScreen> createState() => _GenericListScreenState();
}

class _GenericListScreenState extends ConsumerState<GenericListScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  Timer? _debounce;

  RecordsKey get _key =>
      (memberId: widget.memberId, module: widget.moduleKey, query: _query);

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => _query = v.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final config = ModuleRegistry.getModuleByKey(widget.moduleKey);
    if (config == null) {
      return Scaffold(
        body: Center(child: Text('Unknown module: ${widget.moduleKey}')),
      );
    }
    final member = ref.watch(memberProvider(widget.memberId));
    final members = ref.watch(membersProvider).valueOrNull ?? const [];
    final colorIndex =
        members.indexWhere((m) => m.id == widget.memberId).clamp(0, 99);
    final records = ref.watch(recordsProvider(_key));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StandardAppHeader(
            title: config.domainName,
            onBack: () => context.pop(),
            actions: [
              if (VitalChartConfig.getConfig(widget.moduleKey) != null)
                IconButton(
                  tooltip: 'Trends',
                  icon: const Icon(
                    Icons.show_chart_rounded,
                    color: AppColors.primary,
                  ),
                  onPressed: () => context.push(
                    Routes.vitalChart(widget.moduleKey, widget.memberId),
                  ),
                ),
            ],
          ),
          if (member != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.spacingL,
                2,
                AppDimens.spacingL,
                8,
              ),
              child: ActiveMemberContextPill(
                member: member,
                colorIndex: colorIndex,
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimens.spacingL,
              4,
              AppDimens.spacingL,
              AppDimens.spacingS,
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search ${config.domainName.toLowerCase()}…',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
              onChanged: (v) {
                setState(() {});
                _onSearch(v);
              },
            ),
          ),
          Expanded(
            child: records.when(
              skipLoadingOnReload: true,
              loading: () => const ShimmerLoading(),
              error: (e, _) => LoadErrorView(
                error: e,
                onRetry: () => ref.invalidate(recordsProvider(_key)),
              ),
              data: (page) {
                if (page.items.isEmpty) {
                  return _query.isNotEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              'Nothing matches “$_query”',
                              style: AppTypography.body,
                            ),
                          ),
                        )
                      : EmptyStateWidget(
                          icon: config.icon,
                          title: config.emptyStateTitle,
                          description: config.emptyStateDescription,
                          ctaLabel: config.emptyStateCTA,
                          onCta: () => context.push(
                            Routes.healthAdd(widget.moduleKey, widget.memberId),
                          ),
                        );
                }
                final more = page.nextCursor != null;
                return RefreshIndicator(
                  onRefresh: () => ref.refresh(recordsProvider(_key).future),
                  child: ListView.builder(
                    padding: const EdgeInsets.only(top: 4, bottom: 96),
                    itemCount: page.items.length + (more ? 1 : 0),
                    itemBuilder: (_, i) {
                      if (i == page.items.length) {
                        ref.read(recordsProvider(_key).notifier).loadMore();
                        return const Padding(
                          padding: EdgeInsets.all(AppDimens.spacingL),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final r = page.items[i];
                      return GenericRecordCard(
                        title: RecordFormat.title(config, r),
                        subtitle: RecordFormat.subtitle(config, r),
                        date: r.recordDate,
                        icon: config.icon,
                        moduleKey: widget.moduleKey,
                        onTap: () => context.push(
                          Routes.healthDetail(widget.moduleKey, r.id),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: AnimatedFab(
        tooltip: 'Add ${config.domainName}',
        onPressed: () =>
            context.push(Routes.healthAdd(widget.moduleKey, widget.memberId)),
      ),
    );
  }
}
