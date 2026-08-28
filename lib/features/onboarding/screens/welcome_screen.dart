import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/dish_image.dart';
import '../../../core/widgets/dishly_mark.dart';
import '../../../core/widgets/entrance.dart';
import '../../recommendations/data/dish_imagery.dart';
import '../../recommendations/screens/recommendations_screen.dart';
import '../state/taste_profile_controller.dart';
import 'onboarding_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<TasteProfileController>();

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _HeroPlate(image: DishImagery.hero),
          SafeArea(
            child: Padding(
              padding: Space.screenX,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: Space.lg),
                  const Entrance(child: DishlyMark()),
                  const Spacer(),
                  const Entrance(
                    delay: Duration(milliseconds: 120),
                    child: _Eyebrow('YOUR NEXT MEAL, INTELLIGENTLY CHOSEN'),
                  ),
                  const SizedBox(height: Space.md),
                  const Entrance(
                    delay: Duration(milliseconds: 200),
                    child: Text(
                      'Discover meals\nyou’ll actually love.',
                      style: AppType.hero,
                    ),
                  ),
                  const SizedBox(height: Space.lg),
                  const Entrance(
                    delay: Duration(milliseconds: 280),
                    child: Text(
                      'Answer five quick questions. Dishly reads your taste, '
                      'your lifestyle and your appetite for heat, then plates a '
                      'menu built for you.',
                      style: AppType.body,
                    ),
                  ),
                  const SizedBox(height: Space.xxl),
                  Entrance(
                    delay: const Duration(milliseconds: 360),
                    child: AppButton(
                      label: 'Get started',
                      icon: Icons.arrow_forward_rounded,
                      onPressed: () => _startOnboarding(context),
                    ),
                  ),
                  if (profile.hasSavedProfile) ...[
                    const SizedBox(height: Space.md),
                    Entrance(
                      delay: const Duration(milliseconds: 420),
                      child: AppButton(
                        label: 'Use my saved taste profile',
                        tone: AppButtonTone.outline,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const RecommendationsScreen(),
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: Space.xxl),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _startOnboarding(BuildContext context) {
    context.read<TasteProfileController>().startFresh();
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const OnboardingScreen()));
  }
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 18, height: 1.5, color: AppColors.saffron),
        const SizedBox(width: Space.sm),
        Flexible(
          child: Text(
            text,
            style: AppType.micro.copyWith(color: AppColors.saffron),
          ),
        ),
      ],
    );
  }
}

class _HeroPlate extends StatefulWidget {
  const _HeroPlate({required this.image});

  final String image;

  @override
  State<_HeroPlate> createState() => _HeroPlateState();
}

class _HeroPlateState extends State<_HeroPlate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) => Transform.scale(
              scale: still ? 1.06 : 1.02 + _controller.value * 0.08,
              alignment: Alignment.topCenter,
              child: child,
            ),
            child: Align(
              alignment: Alignment.topCenter,
              child: FractionallySizedBox(
                heightFactor: 0.72,
                widthFactor: 1,
                child: DishImage(image: widget.image, seed: 'dishly-hero'),
              ),
            ),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.0, 0.34, 0.62, 0.78],
              colors: [
                Color(0x99100E0C),
                Color(0x33100E0C),
                Color(0xE6100E0C),
                AppColors.char,
              ],
            ),
          ),
        ),
      ],
    );
  }
}
