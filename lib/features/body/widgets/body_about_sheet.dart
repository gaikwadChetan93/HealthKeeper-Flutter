import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../body_licenses.dart';
import 'body_area_list.dart';
import 'body_disclaimer.dart';

/// How Body Insights works, what the colours mean, privacy, and the model's credits.
Future<void> showBodyAboutSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(
            AppDimens.spacingL, 0, AppDimens.spacingL, 32),
        children: [
          Text('About Body Insights', style: AppTypography.sectionTitle),
          const SizedBox(height: 10),
          const _Para(
            'Body Insights places lab results on the parts of the body they '
            'relate to. A link between a test and a body area comes from Health '
            'Keeper’s list of tests, with the reason written next to each result.',
          ),
          const _Para(
            'A result is "outside range" when it is above or below the range '
            'printed on its report, or a guideline range when the report had '
            'none. That alone doesn’t say anything is wrong with an organ. '
            'Some results, such as cholesterol, are risk markers: they are '
            'shown as related, not as being about the organ itself.',
          ),
          const _Para(
            'A part with no results isn’t shown as healthy: it just has '
            'nothing linked with it yet.',
          ),
          const SizedBox(height: 4),
          Text('COLOURS', style: AppTypography.eyebrow),
          const BodyLegend(),
          const SizedBox(height: 16),
          Text('PRIVACY', style: AppTypography.eyebrow),
          const SizedBox(height: 6),
          const _Para(
            'The 3D body is drawn on this phone, from a model that comes with '
            'the app, with no internet connection. It is only told which areas '
            'to colour, never your values, names or dates. Nothing is saved on '
            'the phone; original reports are shown from memory and not kept.',
          ),
          Text('CREDITS', style: AppTypography.eyebrow),
          const SizedBox(height: 6),
          const _Para(anatomyCredit),
          const _Para(
              'Licence: Creative Commons Attribution 4.0, $anatomyLicenceUrl'),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => showLicensePage(context: context),
              child: const Text('All licences'),
            ),
          ),
          const SizedBox(height: 8),
          const BodyDisclaimer(),
        ],
      ),
    ),
  );
}

class _Para extends StatelessWidget {
  final String text;
  const _Para(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(text, style: AppTypography.bodySecondary),
      );
}
