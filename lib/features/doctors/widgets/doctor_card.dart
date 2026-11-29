import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/models/doctor.dart';
import '../../../core/widgets/colored_avatar.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/load_error_view.dart';

/// Opens the phone's dialler with the doctor's number.
Future<void> callDoctor(BuildContext context, Doctor d) async {
  final phone = d.phone?.replaceAll(RegExp(r'[^0-9+]'), '');
  if (phone == null || phone.isEmpty) return;
  final ok = await launchUrl(Uri(scheme: 'tel', path: phone));
  if (!ok && context.mounted) showMessage(context, 'Couldn’t open the dialler');
}

/// A doctor card in the Care Team directory.
class DoctorCard extends StatelessWidget {
  final Doctor doctor;
  final int colorIndex;
  final VoidCallback onTap;

  const DoctorCard({
    super.key,
    required this.doctor,
    required this.onTap,
    this.colorIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    final d = doctor;
    final usage = d.recordCount == 0
        ? 'No records linked yet'
        : '${d.recordCount} record${d.recordCount == 1 ? '' : 's'}'
            '${d.lastRecordDate == null ? '' : ' · last ${DateFormat('d MMM yyyy').format(d.lastRecordDate!)}'}';

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.spacingL,
        vertical: 5,
      ),
      child: HkCard(
        radius: AppDimens.radiusTile,
        padding: const EdgeInsets.all(14),
        onTap: onTap,
        child: Row(
          children: [
            ColoredAvatar(
              name: d.name.replaceFirst(
                RegExp(r'^dr\.?\s*', caseSensitive: false),
                '',
              ),
              colorIndex: colorIndex,
              size: 48,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    d.name,
                    style: AppTypography.cardTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (d.subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      d.subtitle,
                      style: AppTypography.bodySecondary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 3),
                  Text(usage, style: AppTypography.captionSmall),
                ],
              ),
            ),
            if (d.phone != null)
              IconButton(
                tooltip: 'Call ${d.phone}',
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.primaryContainer,
                  minimumSize: const Size(44, 44),
                ),
                icon: const Icon(
                  Icons.phone_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
                onPressed: () => callDoctor(context, d),
              ),
            const SizedBox(width: 2),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textFaint),
          ],
        ),
      ),
    );
  }
}
