import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

class MedicalFloatingBackground extends StatefulWidget {
  const MedicalFloatingBackground({
    super.key,
    required this.child,
    this.intensity = 1.0,
    this.backgroundColor,
    this.tintColor,
  });

  final double intensity;
  final Color? backgroundColor;
  final Color? tintColor;
  final Widget child;

  @override
  State<MedicalFloatingBackground> createState() =>
      _MedicalFloatingBackgroundState();
}

class _MedicalFloatingBackgroundState extends State<MedicalFloatingBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  List<_Particle> _particles = const [];
  Size? _lastSize;

  double _sizeDelta(Size a, Size b) {
    final dw = (a.width - b.width).abs();
    final dh = (a.height - b.height).abs();
    return max(dw, dh);
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _ensureParticles(Size size, {int seed = 42}) {
 
    if (_lastSize != null &&
        _sizeDelta(size, _lastSize!) < 1.0 &&
        _particles.isNotEmpty) {
      return;
    }

    _lastSize = size;
    final rnd = Random(seed);

    final baseCount = 18;
    final count = (baseCount * widget.intensity.clamp(0.5, 2.0)).round();

    _particles = List.generate(count, (i) {
      final type =
          _ParticleType.values[rnd.nextInt(_ParticleType.values.length)];
      final z = rnd.nextDouble(); 
      final radius =
          lerpDouble(10, 42, 1 - z)! * (0.85 + rnd.nextDouble() * 0.6);

      return _Particle(
        type: type,
        x0: rnd.nextDouble() * size.width,
        y0: rnd.nextDouble() * size.height,
        radius: radius,
        dx: lerpDouble(-90, 90, rnd.nextDouble())!,
        dy: lerpDouble(-70, 70, rnd.nextDouble())!,
        phase: rnd.nextDouble() * pi * 2,
        alpha: lerpDouble(0.05, 0.16, 1 - z)!,
        rot: lerpDouble(-0.8, 0.8, rnd.nextDouble())!,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = widget.backgroundColor ??
        (theme.brightness == Brightness.dark
            ? const Color(0xFF0B1220)
            : const Color(0xFFF7FAFF));
    final tint = widget.tintColor ?? (theme.colorScheme.primary).withOpacity(0.9);

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        _ensureParticles(size);

        return Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: bg),
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(-0.6, -0.7),
                    radius: 1.2,
                    colors: [
                      tint.withOpacity(
                        theme.brightness == Brightness.dark ? 0.10 : 0.08,
                      ),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _MedicalFloatPainter(
                      t: _controller.value,
                      particles: _particles,
                      tint: tint,
                      brightness: theme.brightness,
                      intensity: widget.intensity,
                    ),
                  );
                },
              ),
            ),
            widget.child,
          ],
        );
      },
    );
  }
}

enum _ParticleType { blob, plus, ring }

class _Particle {
  _Particle({
    required this.type,
    required this.x0,
    required this.y0,
    required this.radius,
    required this.dx,
    required this.dy,
    required this.phase,
    required this.alpha,
    required this.rot,
  });

  final _ParticleType type;
  final double x0;
  final double y0;
  final double radius;
  final double dx;
  final double dy;
  final double phase;
  final double alpha;
  final double rot;
}

class _MedicalFloatPainter extends CustomPainter {
  _MedicalFloatPainter({
    required this.t,
    required this.particles,
    required this.tint,
    required this.brightness,
    required this.intensity,
  });

  final double t; // 0..1
  final List<_Particle> particles;
  final Color tint;
  final Brightness brightness;
  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    
    final baseBob = (brightness == Brightness.dark) ? 10.0 : 14.0;
    final bob = baseBob * intensity.clamp(0.6, 1.6);

    for (final p in particles) {
     
      final x = _wrap(p.x0 + p.dx * t, size.width);
      final y = _wrap(p.y0 + p.dy * t, size.height);


      final b = sin((t * 2 * pi) + p.phase) * bob;
      final angle = (t * 2 * pi * p.rot) + p.phase * 0.2;

      final center = Offset(x, y + b);

      switch (p.type) {
        case _ParticleType.blob:
          _drawBlob(canvas, center, p.radius, angle, p.alpha);
          break;
        case _ParticleType.plus:
          _drawPlus(canvas, center, p.radius * 0.9, angle, p.alpha);
          break;
        case _ParticleType.ring:
          _drawRing(canvas, center, p.radius, angle, p.alpha);
          break;
      }
    }
  }

  double _wrap(double v, double max) {
    if (max <= 0) return 0;
    var r = v % max;
    if (r < 0) r += max;
    return r;
  }

  void _drawBlob(Canvas canvas, Offset c, double r, double a, double alpha) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..color = tint.withOpacity(alpha);

    final glow = Paint()
      ..style = PaintingStyle.fill
      ..color = tint.withOpacity(alpha * 0.45);

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(a);

    final path = Path();
  
    final k = r * 0.55;
    path.moveTo(0, -r);
    path.cubicTo(k, -r, r, -k, r, 0);
    path.cubicTo(r, k, k, r, 0, r);
    path.cubicTo(-k, r, -r, k, -r, 0);
    path.cubicTo(-r, -k, -k, -r, 0, -r);
    path.close();

    canvas.drawPath(path.shift(const Offset(2, 2)), glow);
    canvas.drawPath(path, paint);

    canvas.restore();
  }

  void _drawPlus(Canvas canvas, Offset c, double r, double a, double alpha) {
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.2, r * 0.12)
      ..strokeCap = StrokeCap.round
      ..color = tint.withOpacity(alpha * 1.35);

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(a);

    final len = r;
    canvas.drawLine(Offset(-len, 0), Offset(len, 0), stroke);
    canvas.drawLine(Offset(0, -len), Offset(0, len), stroke);

    canvas.restore();
  }

  void _drawRing(Canvas canvas, Offset c, double r, double a, double alpha) {
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.0, r * 0.07)
      ..color = tint.withOpacity(alpha);

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(a);

    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: r * 2.1, height: r * 1.6),
      stroke,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MedicalFloatPainter oldDelegate) {
    return oldDelegate.t != t ||
        oldDelegate.particles != particles ||
        oldDelegate.tint != tint ||
        oldDelegate.brightness != brightness ||
        oldDelegate.intensity != intensity;
  }
}