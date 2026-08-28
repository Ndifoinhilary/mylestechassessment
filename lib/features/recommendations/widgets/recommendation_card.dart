import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/dish_image.dart';
import '../../../core/widgets/heat_gauge.dart';
import '../../../core/widgets/match_seal.dart';
import '../../../core/widgets/tag_pill.dart';
import '../models/food_recommendation.dart';

class RecommendationCard extends StatefulWidget {
  const RecommendationCard({
    super.key,
    required this.meal,
    required this.onOpen,
  });

  final FoodRecommendation meal;
  final VoidCallback onOpen;

  @override
  State<RecommendationCard> createState() => _RecommendationCardState();
}

class _RecommendationCardState extends State<RecommendationCard> {
  bool _reasonOpen = false;

  @override
  Widget build(BuildContext context) {
    final meal = widget.meal;

    return GestureDetector(
      onTap: widget.onOpen,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.only(bottom: Space.xl),
        decoration: BoxDecoration(
          color: AppColors.ember,
          borderRadius: Radii.card,
          border: Border.all(color: AppColors.grate),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Photo(meal: meal),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.xl,
                Space.md,
                Space.xl,
                Space.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          meal.cuisine.toUpperCase(),
                          style: AppType.micro.copyWith(
                            color: AppColors.saffron,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: Space.md),
                      HeatGauge(level: meal.heat),
                    ],
                  ),
                  const SizedBox(height: Space.sm),
                  Text(meal.name, style: AppType.dish),
                  const SizedBox(height: Space.sm),
                  Text(
                    meal.description,
                    style: AppType.body,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (meal.tags.isNotEmpty) ...[
                    const SizedBox(height: Space.lg),
                    Wrap(
                      spacing: Space.sm,
                      runSpacing: Space.sm,
                      children: [
                        for (final tag in meal.tags.take(3)) TagPill(tag),
                      ],
                    ),
                  ],
                  const SizedBox(height: Space.lg),
                  _WhyThis(
                    reason: meal.reason,
                    open: _reasonOpen,
                    onToggle: () => setState(() => _reasonOpen = !_reasonOpen),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.meal});

  final FoodRecommendation meal;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 208,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(21),
              ),
              child: DishImage(image: meal.image, seed: meal.name),
            ),
          ),
          Positioned(
            right: Space.xl,
            bottom: -22,
            child: MatchSeal(score: meal.matchScore),
          ),
          if (meal.source == RecommendationSource.ai)
            const Positioned(left: Space.lg, top: Space.lg, child: _AiBadge()),
        ],
      ),
    );
  }
}

class _AiBadge extends StatelessWidget {
  const _AiBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.char.withValues(alpha: 0.72),
        borderRadius: Radii.pill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.auto_awesome_rounded,
            size: 12,
            color: AppColors.saffron,
          ),
          const SizedBox(width: 6),
          Text(
            'AI PICK',
            style: AppType.micro.copyWith(color: AppColors.cream),
          ),
        ],
      ),
    );
  }
}

class _WhyThis extends StatelessWidget {
  const _WhyThis({
    required this.reason,
    required this.open,
    required this.onToggle,
  });

  final String reason;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          button: true,
          expanded: open,
          child: GestureDetector(
            onTap: onToggle,
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              height: 32,
              child: Row(
                children: [
                  Text(
                    'Why this?',
                    style: AppType.small.copyWith(
                      color: AppColors.saffron,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: Space.xs),
                  AnimatedRotation(
                    turns: open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 240),
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: AppColors.saffron,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedCrossFade(
          firstChild: const SizedBox(width: double.infinity),
          secondChild: Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: Space.sm),
            decoration: BoxDecoration(
              color: AppColors.emberHigh,
              borderRadius: Radii.control,
              border: Border.all(color: AppColors.grate),
            ),
            clipBehavior: Clip.antiAlias,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(
                    width: 2,
                    child: ColoredBox(color: AppColors.saffron),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(Space.lg),
                      child: Text(reason, style: AppType.small),
                    ),
                  ),
                ],
              ),
            ),
          ),
          crossFadeState: open
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 260),
          sizeCurve: Curves.easeOutCubic,
        ),
      ],
    );
  }
}
