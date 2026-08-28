import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

class DetailSection extends StatelessWidget {
  const DetailSection({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title.toUpperCase(), style: AppType.micro),
        const SizedBox(height: Space.md),
        const Divider(color: AppColors.grate, height: 1),
        const SizedBox(height: Space.lg),
        child,
      ],
    );
  }
}

class IngredientList extends StatelessWidget {
  const IngredientList({super.key, required this.ingredients});

  final List<String> ingredients;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final ingredient in ingredients)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 7),
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    color: AppColors.saffron,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: Space.md),
                Expanded(child: Text(ingredient, style: AppType.bodyStrong)),
              ],
            ),
          ),
      ],
    );
  }
}

class WhyItMatches extends StatelessWidget {
  const WhyItMatches({super.key, required this.reason, required this.score});

  final String reason;
  final int score;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Space.xl),
      decoration: BoxDecoration(
        color: AppColors.ember,
        borderRadius: Radii.card,
        border: Border.all(color: AppColors.saffron.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                size: 16,
                color: AppColors.saffron,
              ),
              const SizedBox(width: Space.sm),
              Text(
                'WHY IT MATCHES YOU',
                style: AppType.micro.copyWith(color: AppColors.saffron),
              ),
            ],
          ),
          const SizedBox(height: Space.md),
          Text(reason, style: AppType.bodyStrong),
          const SizedBox(height: Space.lg),
          _MatchBar(score: score),
        ],
      ),
    );
  }
}

class _MatchBar extends StatelessWidget {
  const _MatchBar({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: score / 100),
            duration: const Duration(milliseconds: 720),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 5,
                backgroundColor: AppColors.grate,
                valueColor: const AlwaysStoppedAnimation(AppColors.saffron),
              ),
            ),
          ),
        ),
        const SizedBox(width: Space.md),
        Text(
          '$score% match',
          style: AppType.small.copyWith(
            color: AppColors.cream,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
