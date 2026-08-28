import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Food photography from the bundled library, with a plated fallback so a
/// missing asset still reads as a deliberate tile rather than a broken box.
class DishImage extends StatelessWidget {
  const DishImage({
    super.key,
    required this.image,
    required this.seed,
    this.fit = BoxFit.cover,
  });

  final String? image;
  final String seed;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final asset = image;
    if (asset == null || asset.isEmpty) return _PlatedFallback(seed: seed);

    return LayoutBuilder(
      builder: (context, constraints) {
        final ratio = MediaQuery.devicePixelRatioOf(context);
        final scaled = constraints.maxWidth.isFinite
            ? (constraints.maxWidth * ratio).round()
            : 0;

        return Image.asset(
          asset,
          fit: fit,
          cacheWidth: scaled > 0 ? scaled : null,
          filterQuality: FilterQuality.medium,
          errorBuilder: (context, _, _) => _PlatedFallback(seed: seed),
          frameBuilder: (context, child, frame, wasSynchronous) {
            if (wasSynchronous) return child;
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              child: frame == null
                  ? _PlatedFallback(seed: seed, shimmer: true)
                  : child,
            );
          },
        );
      },
    );
  }
}

class _PlatedFallback extends StatelessWidget {
  const _PlatedFallback({required this.seed, this.shimmer = false});

  final String seed;
  final bool shimmer;

  static const _hues = [24.0, 38.0, 12.0, 46.0, 6.0, 32.0];

  @override
  Widget build(BuildContext context) {
    final hue = _hues[seed.hashCode.abs() % _hues.length];
    final top = HSLColor.fromAHSL(1, hue, 0.42, 0.22).toColor();
    final bottom = HSLColor.fromAHSL(1, hue - 8, 0.36, 0.11).toColor();

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [top, bottom],
        ),
      ),
      child: Center(
        child: Icon(
          shimmer ? Icons.local_dining_rounded : Icons.ramen_dining_rounded,
          size: 34,
          color: AppColors.cream.withValues(alpha: 0.18),
        ),
      ),
    );
  }
}
