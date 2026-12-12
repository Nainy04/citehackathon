import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_visual_tokens.dart';

/// Ambient Midnight Focus spatial backdrop with static soft radial lighting.
/// Wrapped in [RepaintBoundary] so scrolling content never repaints the backdrop.
class SpatialBackground extends StatelessWidget {
  const SpatialBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSpatialTokens.of(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [tokens.bgTop, tokens.bgBottom],
                stops: const [0.0, 0.55],
              ),
            ),
            child: CustomPaint(
              painter: _AmbientGlowPainter(
                primaryGlow: tokens.ambientPrimary,
                secondaryGlow: tokens.ambientSecondary,
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _AmbientGlowPainter extends CustomPainter {
  const _AmbientGlowPainter({
    required this.primaryGlow,
    required this.secondaryGlow,
  });

  final Color primaryGlow;
  final Color secondaryGlow;

  @override
  void paint(Canvas canvas, Size size) {
    final topRightCenter = Offset(size.width * 0.85, size.height * 0.08);
    final topRightRadius = size.width * 0.65;
    final primaryPaint = Paint()
      ..shader =
          RadialGradient(
            colors: [primaryGlow, primaryGlow.withValues(alpha: 0)],
          ).createShader(
            Rect.fromCircle(center: topRightCenter, radius: topRightRadius),
          );
    canvas.drawCircle(topRightCenter, topRightRadius, primaryPaint);

    final bottomLeftCenter = Offset(size.width * 0.12, size.height * 0.78);
    final bottomLeftRadius = size.width * 0.55;
    final secondaryPaint = Paint()
      ..shader =
          RadialGradient(
            colors: [secondaryGlow, secondaryGlow.withValues(alpha: 0)],
          ).createShader(
            Rect.fromCircle(center: bottomLeftCenter, radius: bottomLeftRadius),
          );
    canvas.drawCircle(bottomLeftCenter, bottomLeftRadius, secondaryPaint);
  }

  @override
  bool shouldRepaint(_AmbientGlowPainter oldDelegate) =>
      oldDelegate.primaryGlow != primaryGlow ||
      oldDelegate.secondaryGlow != secondaryGlow;
}

/// Selective Apple Liquid Glass-inspired container.
///
/// Set [useBlur] to `true` only for floating docks, search bars, hero modals,
/// or focal overlays so lists remain fast at 60 FPS.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = AppRadii.glass,
    this.blurSigma = 12,
    this.useBlur = false,
    this.tintColor,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double blurSigma;
  final bool useBlur;
  final Color? tintColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSpatialTokens.of(context);
    final radius = BorderRadius.circular(borderRadius);
    final baseTint = tintColor ?? tokens.glassSurface;
    final stroke = borderColor ?? tokens.glassBorder;

    Widget content = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.alphaBlend(tokens.glassHighlight, baseTint), baseTint],
        ),
        border: Border.all(color: stroke, width: 0.9),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );

    if (useBlur) {
      content = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: content,
        ),
      );
    }

    if (margin != null) {
      content = Padding(padding: margin!, child: content);
    }
    return content;
  }
}

/// Interactive spatial card with subtle press-scale micro-interaction (120 ms)
/// that never intercepts scrolling or delays callbacks.
class SpatialCard extends StatefulWidget {
  const SpatialCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.borderRadius = AppRadii.lg,
    this.color,
    this.borderColor,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? color;
  final Color? borderColor;

  @override
  State<SpatialCard> createState() => _SpatialCardState();
}

class _SpatialCardState extends State<SpatialCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSpatialTokens.of(context);
    final radius = BorderRadius.circular(widget.borderRadius);
    final reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return AnimatedScale(
      scale: (_pressed && widget.onTap != null && !reducedMotion) ? 0.985 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      child: Material(
        color: widget.color ?? tokens.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: widget.borderColor ?? tokens.border.withValues(alpha: 0.75),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: widget.onTap == null
            ? Padding(padding: widget.padding, child: widget.child)
            : InkWell(
                onTap: widget.onTap,
                onHighlightChanged: (active) {
                  if (mounted && _pressed != active) {
                    setState(() => _pressed = active);
                  }
                },
                borderRadius: radius,
                child: Padding(padding: widget.padding, child: widget.child),
              ),
      ),
    );
  }
}

/// Signature 3D-inspired glass focus orb for the Focus Timer screen.
///
/// Purely presentation-only: consumes existing [progress], [timeLabel],
/// [subtitle], [isPaused], and [isIdle] without managing any timer state.
class FocusTimerOrb extends StatelessWidget {
  const FocusTimerOrb({
    super.key,
    required this.progress,
    required this.timeLabel,
    required this.subtitle,
    required this.size,
    this.isPaused = false,
    this.isIdle = true,
  });

  final double progress;
  final String timeLabel;
  final String subtitle;
  final double size;
  final bool isPaused;
  final bool isIdle;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSpatialTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final clamped = progress.isNaN ? 0.0 : progress.clamp(0.0, 1.0);
    final accent = isPaused ? tokens.gold : tokens.mint;

    return RepaintBoundary(
      child: SizedBox.square(
        dimension: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: clamped),
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          builder: (context, animatedProgress, child) {
            return CustomPaint(
              painter: _FocusOrbPainter(
                progress: animatedProgress,
                accentColor: accent,
                trackColor: tokens.border.withValues(alpha: 0.55),
                orbInnerTop: tokens.elevatedSurface,
                orbInnerBottom: tokens.bgBottom,
                rimColor: tokens.glassBorder,
                isIdle: isIdle,
              ),
              child: child,
            );
          },
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(size * 0.14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      timeLabel,
                      style: textTheme.displayMedium?.copyWith(
                        fontSize: (size * 0.22).clamp(42.0, 68.0),
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1.5,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        color: tokens.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xxs,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      border: Border.all(
                        color: accent.withValues(alpha: 0.35),
                        width: 0.8,
                      ),
                    ),
                    child: Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelMedium?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FocusOrbPainter extends CustomPainter {
  const _FocusOrbPainter({
    required this.progress,
    required this.accentColor,
    required this.trackColor,
    required this.orbInnerTop,
    required this.orbInnerBottom,
    required this.rimColor,
    required this.isIdle,
  });

  final double progress;
  final Color accentColor;
  final Color trackColor;
  final Color orbInnerTop;
  final Color orbInnerBottom;
  final Color rimColor;
  final bool isIdle;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outerRadius = size.width / 2;
    final ringStroke = (size.width * 0.048).clamp(10.0, 15.0);
    final ringRadius = outerRadius - ringStroke * 0.9;
    final sphereRadius = ringRadius - ringStroke * 0.75;

    // 1. Soft outer ambient halo
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          accentColor.withValues(alpha: isIdle ? 0.12 : 0.24),
          accentColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: outerRadius));
    canvas.drawCircle(center, outerRadius, haloPaint);

    // 2. Dimensional 3D-inspired inner glass sphere
    final sphereRect = Rect.fromCircle(center: center, radius: sphereRadius);
    final spherePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.32, -0.38),
        radius: 1.05,
        colors: [
          Color.alphaBlend(accentColor.withValues(alpha: 0.08), orbInnerTop),
          orbInnerBottom,
        ],
      ).createShader(sphereRect);
    canvas.drawCircle(center, sphereRadius, spherePaint);

    // 3. Subtle top specular reflection arc inside the sphere
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          rimColor.withValues(alpha: 0.55),
          rimColor.withValues(alpha: 0.06),
        ],
      ).createShader(sphereRect);
    canvas.drawCircle(center, sphereRadius, rimPaint);

    // 4. Progress track
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = ringStroke
      ..color = trackColor;
    canvas.drawCircle(center, ringRadius, trackPaint);

    // 5. Active progress arc with soft glow
    if (progress > 0.002) {
      final sweep = math.pi * 2 * progress;
      final arcRect = Rect.fromCircle(center: center, radius: ringRadius);

      final glowPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ringStroke + 6
        ..strokeCap = StrokeCap.round
        ..color = accentColor.withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawArc(arcRect, -math.pi / 2, sweep, false, glowPaint);

      final arcPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ringStroke
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          startAngle: -math.pi / 2,
          endAngle: -math.pi / 2 + math.pi * 2,
          colors: [accentColor.withValues(alpha: 0.85), accentColor],
          transform: const GradientRotation(-math.pi / 2),
        ).createShader(arcRect);
      canvas.drawArc(arcRect, -math.pi / 2, sweep, false, arcPaint);
    }
  }

  @override
  bool shouldRepaint(_FocusOrbPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.isIdle != isIdle;
}
