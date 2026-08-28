import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/dishly_mark.dart';
import '../../../core/widgets/entrance.dart';
import '../../../core/widgets/tag_pill.dart';
import '../../food_details/screens/food_detail_screen.dart';
import '../../onboarding/models/user_preferences.dart';
import '../../onboarding/screens/onboarding_screen.dart';
import '../../onboarding/state/taste_profile_controller.dart';
import '../models/food_recommendation.dart';
import '../state/recommendations_controller.dart';
import '../widgets/feed_notice.dart';
import '../widgets/feed_states.dart';
import '../widgets/kitchen_loader.dart';
import '../widgets/recommendation_card.dart';

class RecommendationsScreen extends StatefulWidget {
  const RecommendationsScreen({super.key});

  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends State<RecommendationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _generate());
  }

  Future<void> _generate({bool regenerate = false}) {
    final preferences = context.read<TasteProfileController>().preferences;
    return context.read<RecommendationsController>().load(
      preferences,
      regenerate: regenerate,
    );
  }

  Future<void> _surpriseMe() {
    unawaited(HapticFeedback.mediumImpact());
    return _generate(regenerate: true);
  }

  void _editProfile() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const OnboardingScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final feed = context.watch<RecommendationsController>();
    final preferences = context.watch<TasteProfileController>().preferences;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(onEdit: _editProfile),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 320),
                child: switch (feed.status) {
                  FeedStatus.idle || FeedStatus.loading => KitchenLoader(
                    key: const ValueKey('loading'),
                    aiEnabled: feed.aiEnabled,
                  ),
                  FeedStatus.failed => FeedMessageState(
                    key: const ValueKey('failed'),
                    icon: Icons.wifi_off_rounded,
                    title: 'Something went wrong\ngenerating your menu.',
                    body:
                        feed.error ??
                        'The kitchen could not be reached. Try again, or adjust your taste profile.',
                    actionLabel: 'Try again',
                    onAction: _generate,
                    secondaryLabel: 'Edit my taste profile',
                    onSecondary: _editProfile,
                  ),
                  FeedStatus.empty => FeedMessageState(
                    key: const ValueKey('empty'),
                    icon: Icons.no_meals_rounded,
                    title: 'Nothing matched\nthat combination.',
                    body:
                        'Your filters left us with an empty pass. '
                        'Widen a cuisine or protein and we will plate again.',
                    actionLabel: 'Try again',
                    onAction: _generate,
                    secondaryLabel: 'Edit my taste profile',
                    onSecondary: _editProfile,
                  ),
                  FeedStatus.ready => _Feed(
                    key: ValueKey('ready-${feed.round}'),
                    feed: feed,
                    preferences: preferences,
                    onSurprise: _surpriseMe,
                  ),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onEdit});

  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: Space.screenX.add(
        const EdgeInsets.only(top: Space.md, bottom: Space.sm),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const DishlyMark(),
          Semantics(
            button: true,
            label: 'Edit taste profile',
            child: GestureDetector(
              onTap: onEdit,
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 44,
                alignment: Alignment.centerRight,
                child: Row(
                  children: [
                    Text(
                      'EDIT TASTE',
                      style: AppType.micro.copyWith(color: AppColors.ash),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.tune_rounded,
                      size: 16,
                      color: AppColors.ash,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Feed extends StatelessWidget {
  const _Feed({
    super.key,
    required this.feed,
    required this.preferences,
    required this.onSurprise,
  });

  final RecommendationsController feed;
  final UserPreferences preferences;
  final VoidCallback onSurprise;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => onSurprise(),
      color: AppColors.saffron,
      backgroundColor: AppColors.ember,
      child: ListView(
        key: PageStorageKey('feed-${feed.round}'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: Space.screenX.add(
          const EdgeInsets.only(top: Space.lg, bottom: Space.xxxl),
        ),
        children: [
          Entrance(
            child: _Header(preferences: preferences, feed: feed),
          ),
          const SizedBox(height: Space.xxl),
          if (feed.notice != null)
            Entrance(
              delay: const Duration(milliseconds: 80),
              child: FeedNotice(
                message: feed.notice!,
                icon: Icons.cloud_off_rounded,
              ),
            ),
          for (final (index, meal) in feed.meals.indexed)
            Entrance(
              delay: Duration(milliseconds: 90 + index * 70),
              child: RecommendationCard(
                meal: meal,
                onOpen: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        FoodDetailScreen(meal: meal, onSurprise: onSurprise),
                  ),
                ),
              ),
            ),
          const SizedBox(height: Space.sm),
          AppButton(
            label: 'Surprise me',
            tone: AppButtonTone.outline,
            icon: Icons.casino_rounded,
            onPressed: onSurprise,
          ),
          const SizedBox(height: Space.md),
          Center(
            child: Text(
              feed.source == RecommendationSource.ai
                  ? 'Generated live by Gemini for your profile'
                  : 'Matched from the Dishly curated library',
              style: AppType.micro.copyWith(
                color: AppColors.ashDim,
                letterSpacing: 0.6,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.preferences, required this.feed});

  final UserPreferences preferences;
  final RecommendationsController feed;

  @override
  Widget build(BuildContext context) {
    final cuisines = preferences.cuisines.isEmpty
        ? 'everyday'
        : preferences.cuisines.take(2).join(' and ').toLowerCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          feed.round == 0 ? 'MADE FOR YOUR TASTE' : 'A DIFFERENT ANGLE',
          style: AppType.micro.copyWith(color: AppColors.saffron),
        ),
        const SizedBox(height: Space.md),
        Text(
          '${feed.meals.length} picks for\nyour ${preferences.mealType.toLowerCase()}.',
          style: AppType.title,
        ),
        const SizedBox(height: Space.md),
        Text(
          'Built around $cuisines food, '
          '${preferences.spice.label.toLowerCase()} heat and '
          '${preferences.proteins.isEmpty ? 'what you eat' : preferences.proteins.join(', ').toLowerCase()}.',
          style: AppType.body,
        ),
        const SizedBox(height: Space.lg),
        Wrap(
          spacing: Space.sm,
          runSpacing: Space.sm,
          children: [
            for (final tag in preferences.headlineTags)
              TagPill(tag, accent: true),
          ],
        ),
      ],
    );
  }
}
