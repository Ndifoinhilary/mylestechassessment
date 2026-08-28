import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

enum AppButtonTone { solid, outline, quiet }

class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.tone = AppButtonTone.solid,
    this.icon,
    this.busy = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonTone tone;
  final IconData? icon;
  final bool busy;
  final bool expand;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.busy;

  @override
  Widget build(BuildContext context) {
    final solid = widget.tone == AppButtonTone.solid;
    final foreground = switch (widget.tone) {
      AppButtonTone.solid => AppColors.char,
      AppButtonTone.outline => AppColors.cream,
      AppButtonTone.quiet => AppColors.ash,
    };

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.label,
      child: GestureDetector(
        onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
        onTapCancel: _enabled ? () => setState(() => _pressed = false) : null,
        onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
        onTap: _enabled ? widget.onPressed : null,
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          child: AnimatedOpacity(
            opacity: _enabled ? 1 : 0.45,
            duration: const Duration(milliseconds: 160),
            child: Container(
              width: widget.expand ? double.infinity : null,
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: Space.xl),
              decoration: BoxDecoration(
                color: solid ? AppColors.saffron : Colors.transparent,
                borderRadius: Radii.pill,
                border: widget.tone == AppButtonTone.outline
                    ? Border.all(color: AppColors.grate, width: 1.4)
                    : null,
              ),
              child: Row(
                mainAxisSize: widget.expand
                    ? MainAxisSize.max
                    : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.busy)
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: foreground,
                      ),
                    )
                  else ...[
                    Flexible(
                      child: Text(
                        widget.label,
                        style: AppType.button.copyWith(color: foreground),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (widget.icon != null) ...[
                      const SizedBox(width: Space.sm),
                      Icon(widget.icon, size: 18, color: foreground),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
