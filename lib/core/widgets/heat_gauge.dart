import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class HeatGauge extends StatelessWidget {
  const HeatGauge({super.key, required this.level, this.size = 13});

  /// 1 (mild) to 4 (very spicy).
  final int level;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Heat level $level of 4',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(4, (index) {
          final lit = index < level;
          return Padding(
            padding: EdgeInsets.only(right: index == 3 ? 0 : 3),
            child: Icon(
              Icons.local_fire_department_rounded,
              size: size,
              color: lit ? AppColors.chili : AppColors.grate,
            ),
          );
        }),
      ),
    );
  }
}
