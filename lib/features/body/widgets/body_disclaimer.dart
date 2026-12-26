import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/hk_card.dart';

/// The wording agreed for Body Insights; keep it exactly as is.
const bodyDisclaimerText =
    'This visualization helps you understand health information from your '
    'medical records. It is not a diagnostic tool and does not replace '
    'professional medical advice.';

class BodyDisclaimer extends StatelessWidget {
  const BodyDisclaimer({super.key});

  @override
  Widget build(BuildContext context) {
    return HkCard(
      color: AppColors.surfaceMuted,
      showShadow: false,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded,
              size: 18, color: AppColors.textMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(bodyDisclaimerText, style: AppTypography.caption),
          ),
        ],
      ),
    );
  }
}
