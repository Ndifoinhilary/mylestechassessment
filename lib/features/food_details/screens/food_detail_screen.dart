import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/dish_image.dart';
import '../../../core/widgets/heat_gauge.dart';
import '../../../core/widgets/match_seal.dart';
import '../../../core/widgets/tag_pill.dart';
import '../../recommendations/models/food_recommendation.dart';
import '../widgets/detail_sections.dart';

class FoodDetailScreen extends StatelessWidget {
  const FoodDetailScreen({
    super.key,
    required this.meal,
    required this.onSurprise,
  });

  final FoodRecommendation meal;
  final VoidCallback onSurprise;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _DetailHero(meal: meal),
          SliverToBoxAdapter(
            child: Padding(
              padding: Space.screenX.add(
                const EdgeInsets.only(top: Space.xxl, bottom: Space.xxxl),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          meal.cuisine.toUpperCase(),
                          style: AppType.micro.copyWith(
                            color: AppColors.saffron,
                          ),
                        ),
                      ),
                      HeatGauge(level: meal.heat, size: 15),
                    ],
                  ),
                  const SizedBox(height: Space.md),
                  Text(meal.name, style: AppType.title),
                  const SizedBox(height: Space.md),
                  Text(meal.description, style: AppType.body),
                  if (meal.tags.isNotEmpty) ...[
                    const SizedBox(height: Space.xl),
                    Wrap(
                      spacing: Space.sm,
                      runSpacing: Space.sm,
                      children: [for (final tag in meal.tags) TagPill(tag)],
                    ),
                  ],
                  const SizedBox(height: Space.xxl),
                  WhyItMatches(reason: meal.reason, score: meal.matchScore),
                  if (meal.ingredients.isNotEmpty) ...[
                    const SizedBox(height: Space.xxl),
                    DetailSection(
                      title: 'What goes in',
                      child: IngredientList(ingredients: meal.ingredients),
                    ),
                  ],
                  const SizedBox(height: Space.xxl),
                  DetailSection(
                    title: 'Best enjoyed',
                    child: Row(
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          size: 18,
                          color: AppColors.ash,
                        ),
                        const SizedBox(width: Space.md),
                        Expanded(
                          child: Text(meal.occasion, style: AppType.bodyStrong),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Space.xxxl),
                  AppButton(
                    label: 'Suggest another meal',
                    icon: Icons.casino_rounded,
                    onPressed: () {
                      Navigator.of(context).pop();
                      onSurprise();
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailHero extends StatelessWidget {
  const _DetailHero({required this.meal});

  final FoodRecommendation meal;

  @override
  Widget build(BuildContext context) {
    final height = (MediaQuery.sizeOf(context).height * 0.42).clamp(
      260.0,
      400.0,
    );

    return SliverAppBar(
      expandedHeight: height,
      pinned: true,
      stretch: true,
      backgroundColor: AppColors.char,
      surfaceTintColor: Colors.transparent,
      leading: Padding(
        padding: const EdgeInsets.all(Space.sm),
        child: Material(
          color: AppColors.char.withValues(alpha: 0.6),
          shape: const CircleBorder(),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: AppColors.cream),
            tooltip: 'Back to your menu',
            onPressed: Navigator.of(context).pop,
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground],
        background: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            DishImage(image: meal.image, seed: meal.name),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.45, 1.0],
                  colors: AppColors.scrim,
                ),
              ),
            ),
            Positioned(
              right: Space.xl,
              bottom: -26,
              child: MatchSeal(score: meal.matchScore, diameter: 72),
            ),
          ],
        ),
      ),
    );
  }
}
