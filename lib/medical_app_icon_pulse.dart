import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';


class MedicalAppIconPulse extends StatefulWidget {
  const MedicalAppIconPulse({
    super.key,
    required this.iconProvider,
    this.size,
    this.pulseColor,
    this.backgroundColor,
    this.pulseCount = 2,
    this.intensity = 1.0,
    this.showGlow = true,
    this.semanticLabel,
  });

  final ImageProvider iconProvider;


  final double? size;
  final Color? pulseColor;


  final Color? backgroundColor;

  final int pulseCount;

  final double intensity;

  final bool showGlow;

  final String? semanticLabel;

  @override
  State<MedicalAppIconPulse> createState() => _MedicalAppIconPulseState();
}

class _MedicalAppIconPulseState extends State<MedicalAppIconPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(
        milliseconds: (1600 / widget.intensity.clamp(0.6, 1.8)).round(),
      ),
    )..repeat();
  }

  @override
  void didUpdateWidget(covariant MedicalAppIconPulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.intensity != widget.intensity) {
      _controller.duration = Duration(
        milliseconds: (1600 / widget.intensity.clamp(0.6, 1.8)).round(),
      );
      if (!_controller.isAnimating) _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pulse = widget.pulseColor ?? theme.colorScheme.primary;
    final bg = widget.backgroundColor ?? Colors.transparent;

    final ringCount = widget.pulseCount.clamp(1, 4);

    Widget buildForSize(double size) {
      return Semantics(
        label: widget.semanticLabel ?? 'App icon',
        image: true,
        child: SizedBox(
          width: size,
          height: size,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return CustomPaint(
                painter: _IconPulsePainter(
                  t: _controller.value,
                  pulseColor: pulse,
                  backgroundColor: bg,
                  ringCount: ringCount,
                  intensity: widget.intensity,
                  showGlow: widget.showGlow,
                ),
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(size * 0.22),
                    child: Image(
                      image: widget.iconProvider,
                      width: size * 0.78,
                      height: size * 0.78,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
    }

    final explicitSize = widget.size;
    if (explicitSize != null) {
      return buildForSize(explicitSize);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final maxH = constraints.maxHeight;
        final hasBoundedW = maxW.isFinite && maxW > 0;
        final hasBoundedH = maxH.isFinite && maxH > 0;
        final fallback = (MediaQuery.of(context).size.shortestSide * 0.22)
            .clamp(64.0, 120.0);

        double s;
        if (hasBoundedW && hasBoundedH) {
          s = math.min(maxW, maxH);
        } else if (hasBoundedW) {
          s = maxW;
        } else if (hasBoundedH) {
          s = maxH;
        } else {
          s = fallback;
        }

        s = s.clamp(48.0, 160.0);
        return buildForSize(s);
      },
    );
  }
}

class _IconPulsePainter extends CustomPainter {
  _IconPulsePainter({
    required this.t,
    required this.pulseColor,
    required this.backgroundColor,
    required this.ringCount,
    required this.intensity,
    required this.showGlow,
  });

  final double t; // 0..1
  final Color pulseColor;
  final Color backgroundColor;
  final int ringCount;
  final double intensity;
  final bool showGlow;

  @override
  void paint(Canvas canvas, Size size) {
    if (backgroundColor.alpha != 0) {
      final bgPaint = Paint()..color = backgroundColor;
      canvas.drawRect(Offset.zero & size, bgPaint);
    }

    final c = Offset(size.width / 2, size.height / 2);
    final baseR = math.min(size.width, size.height) * 0.34;

    if (showGlow) {
      final glowPaint = Paint()
        ..color = pulseColor.withOpacity(0.18 * intensity.clamp(0.6, 1.4))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
      canvas.drawCircle(c, baseR * 1.05, glowPaint);
    }

    for (var i = 0; i < ringCount; i++) {

      final phase = (t + (i / ringCount)) % 1.0;


      final eased = _easeOutCubic(phase);

      final r = lerpDouble(baseR * 1.05, baseR * 1.75, eased)!;


      final a = (1.0 - eased) * (0.26 * intensity.clamp(0.5, 1.4));

      final ringPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = lerpDouble(2.2, 1.2, eased)!
        ..color = pulseColor.withOpacity(a);

      canvas.drawCircle(c, r, ringPaint);
    }

    final hb = math.sin(t * math.pi * 2) * 0.5 + 0.5; // 0..1
    final dotPaint = Paint()..color = pulseColor.withOpacity(0.10 * hb);
    canvas.drawCircle(c, baseR * 0.55, dotPaint);
  }

  double _easeOutCubic(double x) => 1 - math.pow(1 - x, 3).toDouble();

  @override
  bool shouldRepaint(covariant _IconPulsePainter oldDelegate) {
    return oldDelegate.t != t ||
        oldDelegate.pulseColor != pulseColor ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.ringCount != ringCount ||
        oldDelegate.intensity != intensity ||
        oldDelegate.showGlow != showGlow;
  }
}