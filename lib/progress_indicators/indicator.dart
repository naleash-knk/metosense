import 'dart:async';

import 'package:flutter/material.dart';
import 'package:metosense/medical_app_icon_pulse.dart';
import 'package:metosense/medical_floating_background.dart';
import 'package:metosense/progress_indicators/medical_pulse_loader.dart';

// ignore: must_be_immutable
class Indicator extends StatefulWidget {
  String path;
  Indicator({super.key, required this.path});

  @override
  State<Indicator> createState() => _IndicatorState();
}

class _IndicatorState extends State<Indicator> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, widget.path);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Stack(
        children: [
          const MedicalFloatingBackground(child: SizedBox.shrink()),

          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                MedicalAppIconPulse(
                  iconProvider: const AssetImage('assets/icons/app_icon.png'),
                  size: 110,
                  pulseCount: 2,
                  intensity: 1.0,
                ),

                const SizedBox(height: 40),

                const MedicalPulseFillLoader(),

                const SizedBox(height: 12),

                Text('Loading...', style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
