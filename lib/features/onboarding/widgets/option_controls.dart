import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../models/questionnaire.dart';

/// Multi-answer questions read as a loose cluster of chips; single-answer
/// questions read as a decisive stack of rows. The shape carries the rule.
class OptionChip extends StatelessWidget {
  const OptionChip({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final QuestionOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.saffron.withValues(alpha: 0.14)
                : AppColors.ember,
            borderRadius: Radii.pill,
            border: Border.all(
              color: selected ? AppColors.saffron : AppColors.grate,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                option.icon,
                size: 18,
                color: selected ? AppColors.saffron : AppColors.ash,
              ),
              const SizedBox(width: Space.sm),
              Text(
                option.label,
                style: AppType.bodyStrong.copyWith(
                  color: selected ? AppColors.cream : AppColors.ash,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OptionRow extends StatelessWidget {
  const OptionRow({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final QuestionOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          margin: const EdgeInsets.only(bottom: Space.md),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.saffron.withValues(alpha: 0.12)
                : AppColors.ember,
            borderRadius: Radii.control,
            border: Border.all(
              color: selected ? AppColors.saffron : AppColors.grate,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                option.icon,
                size: 20,
                color: selected ? AppColors.saffron : AppColors.ash,
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: Text(
                  option.label,
                  style: AppType.bodyStrong.copyWith(
                    color: selected ? AppColors.cream : AppColors.ash,
                  ),
                ),
              ),
              AnimatedScale(
                scale: selected ? 1 : 0,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                child: const Icon(
                  Icons.check_circle_rounded,
                  size: 20,
                  color: AppColors.saffron,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
