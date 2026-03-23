import 'package:flutter/material.dart';
import 'package:metosense/progress_indicators/medical_loader_theme.dart';

class MedicalPulseFillLoader extends StatefulWidget {
  const MedicalPulseFillLoader({super.key});

  @override
  State<MedicalPulseFillLoader> createState() =>
      _MedicalPulseFillLoaderState();
}

class _MedicalPulseFillLoaderState extends State<MedicalPulseFillLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loader = Theme.of(context).extension<MedicalLoaderTheme>()!;

    return SizedBox(
      width: 140,
      height: 6,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: AnimatedBuilder(
          animation: _controller,
            builder: (context, child) {
            return FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: _controller.value,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                        loader.primary.withValues(alpha: 0.6),
                      loader.primary,
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
