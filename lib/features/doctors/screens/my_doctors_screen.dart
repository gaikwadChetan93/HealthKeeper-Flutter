import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/route_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/state/doctor_providers.dart';
import '../../../core/widgets/animated_fab.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../core/widgets/standard_app_header.dart';
import '../widgets/doctor_card.dart';

/// The family's doctors. Shared across every family member.
class MyDoctorsScreen extends ConsumerStatefulWidget {
  const MyDoctorsScreen({super.key});

  @override
  ConsumerState<MyDoctorsScreen> createState() => _MyDoctorsScreenState();
}

class _MyDoctorsScreenState extends ConsumerState<MyDoctorsScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final doctors = ref.watch(doctorsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          StandardAppHeader(
            title: 'My Doctors',
            subtitle: 'Shared care team across your family',
            onBack: context.canPop() ? () => context.pop() : null,
          ),
          Expanded(
            child: doctors.when(
              skipLoadingOnReload: true,
              loading: () => const ShimmerLoading(),
              error: (e, _) => LoadErrorView(
                error: e,
                onRetry: () => ref.invalidate(doctorsProvider),
              ),
              data: (list) {
                if (list.isEmpty) {
                  return EmptyStateWidget(
                    icon: Icons.medical_services_outlined,
                    title: 'No Doctors Added Yet',
                    description:
                        'Add your family’s doctors to call them quickly and see every visit, '
                        'prescription and appointment with them.',
                    ctaLabel: 'Add Doctor',
                    onCta: () => context.push(Routes.addDoctor),
                  );
                }
                final q = _query.trim().toLowerCase();
                final filtered = q.isEmpty
                    ? list
                    : list
                        .where(
                          (d) =>
                              d.name.toLowerCase().contains(q) ||
                              (d.speciality ?? '').toLowerCase().contains(q) ||
                              (d.clinic ?? '').toLowerCase().contains(q),
                        )
                        .toList();

                return RefreshIndicator(
                  onRefresh: () => ref.refresh(doctorsProvider.future),
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: 96),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppDimens.spacingL,
                          4,
                          AppDimens.spacingL,
                          10,
                        ),
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Search by name, speciality or clinic…',
                            prefixIcon:
                                const Icon(Icons.search_rounded, size: 20),
                            suffixIcon: _query.isNotEmpty
                                ? IconButton(
                                    tooltip: 'Clear search',
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                    ),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _query = '');
                                    },
                                  )
                                : null,
                          ),
                          onChanged: (v) => setState(() => _query = v),
                        ),
                      ),
                      if (filtered.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(32),
                          child: Center(
                            child: Text(
                              'No doctors match “$_query”',
                              style: AppTypography.body,
                            ),
                          ),
                        )
                      else
                        for (var i = 0; i < filtered.length; i++)
                          DoctorCard(
                            doctor: filtered[i],
                            colorIndex: i,
                            onTap: () => context.push(
                              Routes.doctorDetail(filtered[i].id),
                            ),
                          ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: AnimatedFab(
        tooltip: 'Add Doctor',
        onPressed: () => context.push(Routes.addDoctor),
      ),
    );
  }
}
