import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/hk_primary_button.dart';
import '../../../core/widgets/standard_app_header.dart';

class DataExportScreen extends StatelessWidget {
  const DataExportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          StandardAppHeader(
            title: 'Export My Data',
            onBack: () => context.pop(),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimens.spacingXL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: const Icon(
                        Icons.download_for_offline_outlined,
                        size: 38,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.spacingL),
                  Text(
                    'Your Data, Your Right',
                    style: AppTypography.detailTitle,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Under GDPR Article 20, you have the right to receive '
                    'your personal health data in a structured, portable format.',
                    style: AppTypography.body,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppDimens.spacingXL),
                  const HkCard(
                    large: true,
                    padding: EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('WHAT WILL BE INCLUDED',
                            style: TextStyle(fontSize: 11)),
                        SizedBox(height: 12),
                        _ExportInfoRow(
                          icon: Icons.people_outline_rounded,
                          label: 'Family member profiles',
                        ),
                        SizedBox(height: 10),
                        _ExportInfoRow(
                          icon: Icons.monitor_heart_outlined,
                          label: 'All health records & vitals',
                        ),
                        SizedBox(height: 10),
                        _ExportInfoRow(
                          icon: Icons.biotech_outlined,
                          label: 'Lab reports and test history',
                        ),
                        SizedBox(height: 10),
                        _ExportInfoRow(
                          icon: Icons.medical_services_outlined,
                          label: 'Saved doctors and linked visits',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimens.spacingL),
                  HkCard(
                    color: AppColors.blueSoft,
                    borderColor: const Color(0xFFBFDBFE),
                    showShadow: false,
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          color: AppColors.blueAccent,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Self-serve JSON download is coming in a future update. No export file is generated in this build yet.',
                            style: AppTypography.bodySecondary.copyWith(
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimens.spacingXL),
                  HkPrimaryButton(
                    label: 'Export Coming Soon',
                    icon: Icons.schedule_rounded,
                    secondary: true,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Self-serve data export will be available in an upcoming update.',
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExportInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ExportInfoRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: AppDimens.spacingM),
        Expanded(child: Text(label, style: AppTypography.body)),
      ],
    );
  }
}
