import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// The product's signature mark: a saffron stamp carrying the AI match score,
/// set to overlap the dish photograph like a chef's seal of approval.
class MatchSeal extends StatelessWidget {
  const MatchSeal({super.key, required this.score, this.diameter = 62});

  final int score;
  final double diameter;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$score percent AI match',
      child: Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(
          color: AppColors.saffron,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.char, width: 3),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$score',
              style: AppType.numeral.copyWith(fontSize: diameter * 0.36),
            ),
            SizedBox(height: diameter * 0.03),
            Text(
              'MATCH',
              style: AppType.micro.copyWith(
                fontSize: diameter * 0.115,
                letterSpacing: 1,
                color: AppColors.char.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
