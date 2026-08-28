import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

class TagPill extends StatelessWidget {
  const TagPill(this.label, {super.key, this.accent = false});

  final String label;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: accent
            ? AppColors.saffron.withValues(alpha: 0.12)
            : AppColors.emberHigh,
        borderRadius: Radii.pill,
        border: Border.all(
          color: accent
              ? AppColors.saffron.withValues(alpha: 0.35)
              : AppColors.grate,
        ),
      ),
      child: Text(
        label,
        style: AppType.small.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: accent ? AppColors.saffron : AppColors.ash,
        ),
      ),
    );
  }
}
