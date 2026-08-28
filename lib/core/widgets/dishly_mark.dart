import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// The wordmark reuses the match seal shape, so the brand and the product's
/// core signal are the same object.
class DishlyMark extends StatelessWidget {
  const DishlyMark({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(
            color: AppColors.saffron,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.local_fire_department_rounded,
            size: 17,
            color: AppColors.char,
          ),
        ),
        if (!compact) ...[
          const SizedBox(width: Space.sm),
          Text(
            'DISHLY AI',
            style: AppType.micro.copyWith(
              color: AppColors.cream,
              letterSpacing: 2.4,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }
}
