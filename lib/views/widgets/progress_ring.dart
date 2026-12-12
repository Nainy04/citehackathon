import 'package:flutter/material.dart';

import '../theme/app_visual_tokens.dart';

/// Circular progress (0..1) with any widget in the middle.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.progress,
    required this.child,
    this.size = 120,
    this.strokeWidth = 10,
    this.color,
    this.trackColor,
  });

  final double progress;
  final Widget child;
  final double size;
  final double strokeWidth;
  final Color? color;
  final Color? trackColor;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSpatialTokens.of(context);
    final value = progress.isNaN ? 0.0 : progress.clamp(0.0, 1.0);
    final activeColor = color ?? tokens.mint;

    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.square(
            dimension: size,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: value),
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              builder: (context, animatedValue, _) {
                return CircularProgressIndicator(
                  value: animatedValue,
                  strokeWidth: strokeWidth,
                  strokeCap: StrokeCap.round,
                  color: activeColor,
                  backgroundColor:
                      trackColor ?? tokens.border.withValues(alpha: 0.45),
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.all(strokeWidth + 6),
            child: FittedBox(fit: BoxFit.scaleDown, child: child),
          ),
        ],
      ),
    );
  }
}
