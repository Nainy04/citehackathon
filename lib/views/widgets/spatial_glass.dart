import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_visual_tokens.dart';

/// Atmospheric Obsidian canvas with 3 soft, diffused neon glow orbs
/// (`#00F0FF`, `#8B5CF6`, `#EC4899`) wrapped in [IgnorePointer] and [RepaintBoundary].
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
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [tokens.bgTop, tokens.bgBottom],
                  stops: const [0.0, 0.6],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -90,
                    right: -70,
                    child: _NeonOrb(
                      size: 260,
                      color: tokens.ambientPrimary,
                      blurRadius: 110,
                    ),
                  ),
                  Positioned(
                    top: 180,
                    left: -100,
                    child: _NeonOrb(
                      size: 240,
                      color: tokens.ambientSecondary,
                      blurRadius: 100,
                    ),
                  ),
                  Positioned(
                    bottom: -90,
                    right: -40,
                    child: _NeonOrb(
                      size: 230,
                      color: tokens.ambientTertiary,
                      blurRadius: 95,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _NeonOrb extends StatelessWidget {
  const _NeonOrb({
    required this.size,
    required this.color,
    required this.blurRadius,
  });

  final double size;
  final Color color;
  final double blurRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.22),
            blurRadius: blurRadius,
            spreadRadius: 12,
          ),
        ],
      ),
    );
  }
}

/// Floating Neon-Glass card using [ClipRRect] + [BackdropFilter] (sigma 20),
/// dark smoked-glass gradient fills, 1.2px luminous rim border, and soft outer glow.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = AppRadii.glass,
    this.blurSigma = 20,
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
    final topTint = tintColor ?? tokens.glassSurface;
    final bottomTint =
        tintColor?.withValues(alpha: 0.45) ?? tokens.glassSurfaceBottom;
    final stroke = borderColor ?? tokens.glassBorder;

    Widget content = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [topTint, bottomTint],
        ),
        border: Border.all(color: stroke, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.42),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: tokens.mint.withValues(alpha: 0.08),
            blurRadius: 24,
            spreadRadius: -4,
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

/// Interactive 3D-perspective spatial card with `Matrix4` depth and smooth
/// 220ms tactile press elevation (`AnimatedScale` + `AnimatedContainer`).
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
    final isActive = _pressed && widget.onTap != null && !reducedMotion;

    final matrix = Matrix4.identity()..setEntry(3, 2, 0.001);
    if (isActive) {
      matrix.rotateX(0.025);
    }

    return AnimatedScale(
      scale: isActive ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      child: Transform(
        alignment: Alignment.center,
        transform: matrix,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isActive ? 0.25 : 0.36),
                blurRadius: isActive ? 10 : 18,
                offset: Offset(0, isActive ? 4 : 8),
              ),
              if (isActive)
                BoxShadow(
                  color: tokens.mint.withValues(alpha: 0.14),
                  blurRadius: 16,
                  spreadRadius: -2,
                ),
            ],
          ),
          child: Material(
            color: widget.color ?? tokens.surface,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(
                color:
                    widget.borderColor ??
                    (isActive
                        ? tokens.mint.withValues(alpha: 0.45)
                        : tokens.glassBorder),
                width: 1.2,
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
                    child: Padding(
                      padding: widget.padding,
                      child: widget.child,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Glowing gradient primary CTA button (`#00E5FF` to `#7C3AED`) with soft
/// neon outer glow (`blurRadius: 20, spreadRadius: -2, opacity: 0.45`).
class NeonGradientButton extends StatelessWidget {
  const NeonGradientButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
    this.isLoading = false,
    this.height = 52,
    this.borderRadius = AppRadii.md,
  });

  final VoidCallback? onPressed;
  final String label;
  final IconData? icon;
  final bool isLoading;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    final radius = BorderRadius.circular(borderRadius);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      height: height,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: enabled
              ? const [MidnightPalette.glacierCyan, MidnightPalette.neonViolet]
              : [
                  MidnightPalette.elevatedSurface.withValues(alpha: 0.6),
                  MidnightPalette.graphiteGlass.withValues(alpha: 0.6),
                ],
        ),
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: MidnightPalette.glacierCyan.withValues(alpha: 0.35),
                  blurRadius: 20,
                  spreadRadius: -2,
                  offset: const Offset(-4, 4),
                ),
                BoxShadow(
                  color: MidnightPalette.neonViolet.withValues(alpha: 0.40),
                  blurRadius: 20,
                  spreadRadius: -2,
                  offset: const Offset(4, 6),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: radius,
          child: Center(
            child: isLoading
                ? const SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        label,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Signature 3D-inspired neon-glass focus orb for the Focus Timer screen.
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
    final secondaryAccent = isPaused ? tokens.gold : tokens.lavender;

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
                secondaryAccent: secondaryAccent,
                trackColor: tokens.border.withValues(alpha: 0.6),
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
                        color: accent.withValues(alpha: 0.4),
                        width: 0.9,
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
    required this.secondaryAccent,
    required this.trackColor,
    required this.orbInnerTop,
    required this.orbInnerBottom,
    required this.rimColor,
    required this.isIdle,
  });

  final double progress;
  final Color accentColor;
  final Color secondaryAccent;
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

    // 1. Soft outer neon ambient halo
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          accentColor.withValues(alpha: isIdle ? 0.14 : 0.28),
          secondaryAccent.withValues(alpha: isIdle ? 0.06 : 0.12),
          accentColor.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: outerRadius));
    canvas.drawCircle(center, outerRadius, haloPaint);

    // 2. Dimensional 3D-inspired smoked glass inner sphere
    final sphereRect = Rect.fromCircle(center: center, radius: sphereRadius);
    final spherePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.34, -0.40),
        radius: 1.05,
        colors: [
          Color.alphaBlend(accentColor.withValues(alpha: 0.10), orbInnerTop),
          orbInnerBottom,
        ],
      ).createShader(sphereRect);
    canvas.drawCircle(center, sphereRadius, spherePaint);

    // 3. Luminous rim reflection
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          rimColor.withValues(alpha: 0.65),
          accentColor.withValues(alpha: 0.25),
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

    // 5. Active neon gradient progress arc with outer glow
    if (progress > 0.002) {
      final sweep = math.pi * 2 * progress;
      final arcRect = Rect.fromCircle(center: center, radius: ringRadius);

      final glowPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ringStroke + 8
        ..strokeCap = StrokeCap.round
        ..color = accentColor.withValues(alpha: 0.26)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
      canvas.drawArc(arcRect, -math.pi / 2, sweep, false, glowPaint);

      final arcPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ringStroke
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          startAngle: -math.pi / 2,
          endAngle: -math.pi / 2 + math.pi * 2,
          colors: [accentColor, secondaryAccent, accentColor],
          transform: const GradientRotation(-math.pi / 2),
        ).createShader(arcRect);
      canvas.drawArc(arcRect, -math.pi / 2, sweep, false, arcPaint);
    }
  }

  @override
  bool shouldRepaint(_FocusOrbPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.secondaryAccent != secondaryAccent ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.isIdle != isIdle;
}
