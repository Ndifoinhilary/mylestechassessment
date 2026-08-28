import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';

class FeedMessageState extends StatelessWidget {
  const FeedMessageState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  });

  final IconData icon;
  final String title;
  final String body;
  final String actionLabel;
  final VoidCallback onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: Space.screenX.add(
          const EdgeInsets.symmetric(vertical: Space.xxxl),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.ember,
                  borderRadius: Radii.control,
                  border: Border.all(color: AppColors.grate),
                ),
                child: Icon(icon, color: AppColors.saffron, size: 24),
              ),
            ),
            const SizedBox(height: Space.xl),
            Text(title, style: AppType.title),
            const SizedBox(height: Space.md),
            Text(body, style: AppType.body),
            const SizedBox(height: Space.xxl),
            AppButton(
              label: actionLabel,
              icon: Icons.refresh_rounded,
              onPressed: onAction,
            ),
            if (secondaryLabel != null && onSecondary != null) ...[
              const SizedBox(height: Space.md),
              AppButton(
                label: secondaryLabel!,
                tone: AppButtonTone.outline,
                onPressed: onSecondary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
