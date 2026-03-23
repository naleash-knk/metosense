import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:metosense/screens/dashboards/reference_ranges.dart';

class BmiCalculatorCard extends StatefulWidget {
  const BmiCalculatorCard({
    super.key,
    required this.age,
    required this.heightCm,
    required this.weightKg,
  });

  final int age;
  final int heightCm;
  final int weightKg;

  @override
  State<BmiCalculatorCard> createState() => _BmiCalculatorCardState();
}

class _BmiCalculatorCardState extends State<BmiCalculatorCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _needleT;
  late Animation<double> _bmiValue;

  double _lastBmi = 0;

  static const double _minBmi = 10;
  static const double _maxBmi = 45;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    final initial = _computeBmi(widget.heightCm, widget.weightKg) ?? 0;
    _lastBmi = initial;
    _needleT = AlwaysStoppedAnimation(_bmiToT(initial));
    _bmiValue = AlwaysStoppedAnimation(initial);
  }

  @override
  void didUpdateWidget(covariant BmiCalculatorCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    final next = _computeBmi(widget.heightCm, widget.weightKg) ?? 0;
    if ((next - _lastBmi).abs() < 0.0001) return;

    final startNeedle = _bmiToT(_lastBmi);
    final endNeedle = _bmiToT(next);

    _controller.stop();
    _controller.value = 0;
    _needleT = Tween<double>(begin: startNeedle, end: endNeedle).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _bmiValue = Tween<double>(begin: _lastBmi, end: next).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _lastBmi = next;
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double? _computeBmi(int heightCm, int weightKg) {
    if (heightCm <= 0 || weightKg <= 0) return null;
    final hM = heightCm / 100.0;
    if (hM <= 0) return null;
    return weightKg / (hM * hM);
  }

  double _clampBmi(double bmi) => bmi.clamp(_minBmi, _maxBmi);

  double _bmiToT(double bmi) {
    final clamped = _clampBmi(bmi);
    return (clamped - _minBmi) / (_maxBmi - _minBmi);
  }

  _BmiBand _bandFor(double bmi) {
    if (bmi < 18.5) return _BmiBand.under;
    if (bmi < 25) return _BmiBand.normal;
    if (bmi < 30) return _BmiBand.over;
    if (bmi < 35) return _BmiBand.obese;
    return _BmiBand.extremelyObese;
  }

  String _recommendationsFor(_BmiBand band) {
    switch (band) {
      case _BmiBand.under:
        return 'Goal: gain weight gradually (about 0.25–0.5 kg/week).\n\n'
            'Diet:\n'
            '• Eat 3 meals + 2–3 snacks/day\n'
            '• Add calorie-dense foods: nuts, peanut butter, avocado, olive oil\n'
            '• Prioritize protein each meal (eggs, fish, chicken, beans, dairy)\n'
            '• Choose complex carbs: rice, oats, whole grains, potatoes\n\n'
            'Lifestyle:\n'
            '• Strength training 2–4x/week\n'
            '• Sleep 7–9 hours; hydrate well';
      case _BmiBand.normal:
        return 'Goal: maintain healthy weight and body composition.\n\n'
            'Diet:\n'
            '• Plate method: ½ vegetables, ¼ protein, ¼ whole grains\n'
            '• Protein 1–2 palms/meal (lean meats, legumes, dairy)\n'
            '• Healthy fats in small amounts (nuts, olive oil, seeds)\n'
            '• Limit sugary drinks and ultra-processed snacks\n\n'
            'Lifestyle:\n'
            '• 150 min/week moderate activity + 2 strength sessions\n'
            '• Keep consistent sleep and meal timing';
      case _BmiBand.over:
        return 'Goal: slow fat loss while preserving muscle (about 0.25–0.75 kg/week).\n\n'
            'Diet:\n'
            '• Create a small calorie deficit (reduce portions slightly)\n'
            '• Increase fiber: vegetables, beans, whole grains\n'
            '• Protein each meal to reduce hunger\n'
            '• Prefer water/zero-sugar drinks; limit fried foods\n\n'
            'Lifestyle:\n'
            '• Daily walking + 2–3 strength sessions/week\n'
            '• Track waist/weight trends weekly';
      case _BmiBand.obese:
        return 'Goal: improved health markers and sustainable weight loss.\n\n'
            'Diet:\n'
            '• Build meals around vegetables + lean protein\n'
            '• Reduce refined carbs/sweets; keep whole carbs portioned\n'
            '• Choose lower-calorie snacks (fruit, yogurt)\n'
            '• Watch liquid calories (juices, sweet tea, soda)\n\n'
            'Lifestyle:\n'
            '• Start with low-impact activity (walking, cycling)\n'
            '• Gradually increase activity; focus on consistency\n\n'
            'Note: consider clinician guidance if you have diabetes, BP, or thyroid issues.';
      case _BmiBand.extremelyObese:
        return 'Goal: prioritize safety and medical support for health-focused weight loss.\n\n'
            'Diet:\n'
            '• Emphasize vegetables + lean protein at every meal\n'
            '• Swap high-calorie drinks/snacks for lower-calorie options\n'
            '• Use smaller plates; plan meals ahead\n\n'
            'Lifestyle:\n'
            '• Start with low-impact movement and short sessions\n'
            '• Add strength training as tolerated\n\n'
            'Recommendation: consult a healthcare professional for a personalized plan.';
    }
  }

  void _showBmiRecommendations(BuildContext context, _BmiBand band) {
    final t = Theme.of(context);
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Diet Recommendations (${band.label})'),
          content: SingleChildScrollView(
            child: Text(
              _recommendationsFor(band),
              style: t.textTheme.bodyMedium,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = t.colorScheme;

    final bmi = _computeBmi(widget.heightCm, widget.weightKg);
    final isReady = widget.heightCm > 0 && widget.weightKg > 0 && widget.age > 0;

    final band = bmi == null ? null : _bandFor(bmi);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'BMI Calculator',
                    style: t.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Reference ranges',
                  onPressed: () => ReferenceRanges.show(context),
                  icon: const Icon(Icons.info_outline),
                ),
                IconButton(
                  tooltip: 'Recommendations',
                  onPressed: band == null
                      ? null
                      : () => _showBmiRecommendations(context, band),
                  icon: const Icon(Icons.message_outlined),
                ),
                if (band != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: band.color(context).withAlpha(28),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: c.outlineVariant),
                    ),
                    child: Text(
                      band.label,
                      style: t.textTheme.labelLarge?.copyWith(
                        color: c.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _ValueChip(label: 'Age', value: _fmtInt(widget.age)),
                const SizedBox(width: 10),
                _ValueChip(label: 'Height', value: _fmtCm(widget.heightCm)),
                const SizedBox(width: 10),
                _ValueChip(label: 'Weight', value: _fmtKg(widget.weightKg)),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 190,
              child: Center(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final needleT = _needleT.value;
                    final shownBmi = _bmiValue.value;
                    return _BmiGauge(
                      needleT: needleT,
                      bmiText: bmi == null ? '—' : shownBmi.toStringAsFixed(1),
                      subtitle: bmi == null
                          ? 'Enter age, height and weight'
                          : 'Your BMI',
                    );
                  },
                ),
              ),
            ),
            if (!isReady) ...[
              const SizedBox(height: 6),
              Text(
                'Tip: Open the menu and fill Age/Height/Weight.',
                style: t.textTheme.bodySmall?.copyWith(
                  color: c.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _fmtInt(int v) => v <= 0 ? '—' : '$v';
String _fmtCm(int v) => v <= 0 ? '—' : '$v cm';
String _fmtKg(int v) => v <= 0 ? '—' : '$v kg';

class _ValueChip extends StatelessWidget {
  const _ValueChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = t.colorScheme;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: c.surfaceContainerHighest.withAlpha(120),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: t.textTheme.labelMedium?.copyWith(
                color: c.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BmiGauge extends StatelessWidget {
  const _BmiGauge({
    required this.needleT,
    required this.bmiText,
    required this.subtitle,
  });

  final double needleT;
  final String bmiText;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = t.colorScheme;

    return AspectRatio(
      aspectRatio: 1.55,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            painter: _BmiGaugePainter(theme: t, needleT: needleT),
            size: Size.infinite,
          ),
          Positioned(
            bottom: 18,
            child: Column(
              children: [
                Text(
                  bmiText,
                  style: t.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: t.textTheme.bodySmall?.copyWith(
                    color: c.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BmiGaugePainter extends CustomPainter {
  _BmiGaugePainter({required this.theme, required this.needleT});

  final ThemeData theme;
  final double needleT;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colorScheme;

    final w = size.width;
    final h = size.height;

    final center = Offset(w / 2, h * 0.92);
    final radius = math.min(w / 2, h * 0.9);

    final stroke = math.max(12.0, radius * 0.14);
    final rect = Rect.fromCircle(center: center, radius: radius);

    final basePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt
      ..color = c.outlineVariant;

    canvas.drawArc(rect, math.pi, math.pi, false, basePaint);

    final bands = <_BandSeg>[
      _BandSeg(fromT: 0.00, toT: 0.25, band: _BmiBand.under),
      _BandSeg(fromT: 0.25, toT: 0.50, band: _BmiBand.normal),
      _BandSeg(fromT: 0.50, toT: 0.66, band: _BmiBand.over),
      _BandSeg(fromT: 0.66, toT: 0.80, band: _BmiBand.obese),
      _BandSeg(fromT: 0.80, toT: 1.00, band: _BmiBand.extremelyObese),
    ];

    for (final seg in bands) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt
        ..color = seg.band.colorFromScheme(c);

      final start = math.pi + (math.pi * seg.fromT);
      final sweep = math.pi * (seg.toT - seg.fromT);
      canvas.drawArc(rect, start, sweep, false, paint);
    }

    final needleAngle = math.pi + (needleT.clamp(0.0, 1.0) * math.pi);
    final needleLen = radius - stroke * 0.85;
    final needleEnd = Offset(
      center.dx + math.cos(needleAngle) * needleLen,
      center.dy + math.sin(needleAngle) * needleLen,
    );

    final needlePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(3, stroke * 0.23)
      ..strokeCap = StrokeCap.round
      ..color = c.onSurface;

    canvas.drawLine(center, needleEnd, needlePaint);

    final hubPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = c.onSurface;
    canvas.drawCircle(center, math.max(6, stroke * 0.22), hubPaint);

    final hubInnerPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = c.surface;
    canvas.drawCircle(center, math.max(3.5, stroke * 0.12), hubInnerPaint);
  }

  @override
  bool shouldRepaint(covariant _BmiGaugePainter oldDelegate) {
    return oldDelegate.needleT != needleT || oldDelegate.theme != theme;
  }
}

enum _BmiBand {
  under('Under weight'),
  normal('Normal weight'),
  over('Overweight'),
  obese('Obese'),
  extremelyObese('Extremely Obese');

  const _BmiBand(this.label);
  final String label;

  Color color(BuildContext context) => colorFromScheme(Theme.of(context).colorScheme);

  Color colorFromScheme(ColorScheme c) {
    switch (this) {
      case _BmiBand.under:
        return c.tertiary;
      case _BmiBand.normal:
        return c.primary;
      case _BmiBand.over:
        return c.secondary;
      case _BmiBand.obese:
        return c.error;
      case _BmiBand.extremelyObese:
        return c.error;
    }
  }
}

class _BandSeg {
  const _BandSeg({required this.fromT, required this.toT, required this.band});

  final double fromT;
  final double toT;
  final _BmiBand band;
}
