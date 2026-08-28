import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.total, required this.current});

  final int total;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Step ${current + 1} of $total',
      child: Row(
        children: List.generate(total, (index) {
          final done = index <= current;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: index == total - 1 ? 0 : 6),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                height: 3,
                decoration: BoxDecoration(
                  color: done ? AppColors.saffron : AppColors.grate,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
