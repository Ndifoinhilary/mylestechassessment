import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

class FeedNotice extends StatelessWidget {
  const FeedNotice({super.key, required this.message, required this.icon});

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: Space.xl),
      padding: const EdgeInsets.all(Space.lg),
      decoration: BoxDecoration(
        color: AppColors.ember,
        borderRadius: Radii.control,
        border: Border.all(color: AppColors.grate),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.saffron),
          const SizedBox(width: Space.md),
          Expanded(child: Text(message, style: AppType.small)),
        ],
      ),
    );
  }
}
