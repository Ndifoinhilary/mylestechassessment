import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

class KitchenLoader extends StatefulWidget {
  const KitchenLoader({super.key, required this.aiEnabled});

  final bool aiEnabled;

  @override
  State<KitchenLoader> createState() => _KitchenLoaderState();
}

class _KitchenLoaderState extends State<KitchenLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();

  Timer? _lineTimer;
  int _line = 0;

  List<String> get _lines => [
    'Reading your palate',
    widget.aiEnabled ? 'Briefing the model' : 'Searching the library',
    'Balancing heat and protein',
    'Plating your picks',
  ];

  @override
  void initState() {
    super.initState();
    _lineTimer = Timer.periodic(const Duration(milliseconds: 1400), (_) {
      if (mounted) setState(() => _line = (_line + 1) % _lines.length);
    });
  }

  @override
  void dispose() {
    _lineTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: Space.screenX,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 116,
              height: 116,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) =>
                    CustomPaint(painter: _BurnerPainter(_controller.value)),
              ),
            ),
            const SizedBox(height: Space.xxl),
            const Text(
              'Finding meals you’ll love…',
              style: AppType.title,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: Space.md),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              child: Text(
                _lines[_line],
                key: ValueKey(_line),
                style: AppType.small.copyWith(color: AppColors.ashDim),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Three burner rings coming up to heat, one after another.
class _BurnerPainter extends CustomPainter {
  const _BurnerPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = AppColors.grate;

    final hot = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    for (var ring = 0; ring < 3; ring++) {
      final radius = size.width / 2 - 6 - ring * 18;
      canvas.drawCircle(center, radius, base);

      final offset = ring * 0.22;
      final phase = (progress + offset) % 1.0;
      hot.color = Color.lerp(
        AppColors.chili,
        AppColors.saffron,
        phase,
      )!.withValues(alpha: 0.35 + 0.65 * sin(phase * pi));

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        phase * 2 * pi,
        pi * 0.75,
        false,
        hot,
      );
    }
  }

  @override
  bool shouldRepaint(_BurnerPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
