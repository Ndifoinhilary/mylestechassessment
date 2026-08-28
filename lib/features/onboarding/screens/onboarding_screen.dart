import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../recommendations/screens/recommendations_screen.dart';
import '../models/questionnaire.dart';
import '../state/taste_profile_controller.dart';
import '../widgets/option_controls.dart';
import '../widgets/step_progress.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<TasteProfileController>();
    final steps = Questionnaire.steps;
    final isLast = _index == steps.length - 1;
    final answered = Questionnaire.isAnswered(_index, profile.preferences);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: Space.screenX.add(const EdgeInsets.only(top: Space.md)),
              child: Row(
                children: [
                  _BackControl(onTap: _back),
                  const SizedBox(width: Space.lg),
                  Expanded(
                    child: StepProgress(total: steps.length, current: _index),
                  ),
                  const SizedBox(width: Space.lg),
                  Text(
                    '${_index + 1}/${steps.length}',
                    style: AppType.micro.copyWith(color: AppColors.ashDim),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: steps.length,
                onPageChanged: (index) => setState(() => _index = index),
                itemBuilder: (context, index) => _QuestionPage(
                  question: steps[index],
                  selections: Questionnaire.selectionsFor(
                    index,
                    profile.preferences,
                  ),
                  onSelect: (label) {
                    HapticFeedback.selectionClick();
                    profile.update(
                      Questionnaire.apply(index, profile.preferences, label),
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: Space.screenX.add(
                const EdgeInsets.only(top: Space.md, bottom: Space.xl),
              ),
              child: AppButton(
                label: isLast ? 'See my menu' : 'Continue',
                icon: isLast
                    ? Icons.auto_awesome_rounded
                    : Icons.arrow_forward_rounded,
                onPressed: answered ? _advance : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _back() {
    if (_index == 0) {
      Navigator.of(context).pop();
      return;
    }
    _pageController.previousPage(
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _advance() async {
    if (_index < Questionnaire.steps.length - 1) {
      await _pageController.nextPage(
        duration: const Duration(milliseconds: 340),
        curve: Curves.easeOutCubic,
      );
      return;
    }

    final profile = context.read<TasteProfileController>();
    await profile.commit();
    if (!mounted) return;

    await Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const RecommendationsScreen()),
    );
  }
}

class _QuestionPage extends StatelessWidget {
  const _QuestionPage({
    required this.question,
    required this.selections,
    required this.onSelect,
  });

  final Question question;
  final Set<String> selections;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: Space.screenX.add(
        const EdgeInsets.only(top: Space.xxl, bottom: Space.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question.eyebrow,
            style: AppType.micro.copyWith(color: AppColors.saffron),
          ),
          const SizedBox(height: Space.md),
          Text(question.prompt, style: AppType.title),
          const SizedBox(height: Space.sm),
          Text(question.helper, style: AppType.body),
          const SizedBox(height: Space.xxl),
          if (question.mode == QuestionMode.multi)
            Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                for (final option in question.options)
                  OptionChip(
                    option: option,
                    selected: selections.contains(option.label),
                    onTap: () => onSelect(option.label),
                  ),
              ],
            )
          else
            Column(
              children: [
                for (final option in question.options)
                  OptionRow(
                    option: option,
                    selected: selections.contains(option.label),
                    onTap: () => onSelect(option.label),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _BackControl extends StatelessWidget {
  const _BackControl({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Go back',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.centerLeft,
          child: const Icon(
            Icons.arrow_back_rounded,
            size: 22,
            color: AppColors.ash,
          ),
        ),
      ),
    );
  }
}
