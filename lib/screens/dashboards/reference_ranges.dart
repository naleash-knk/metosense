import 'package:flutter/material.dart';

class ReferenceRanges {
  static void show(BuildContext context) {
    final t = Theme.of(context);
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Reference Ranges'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Heart Rate & SpO₂', style: t.textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(
                  'SpO₂ (blood oxygen saturation): Normal range 95–100%\n\n'
                  'Resting heart rate:\n'
                  '• Normal: 60–100 bpm\n'
                  '• Tachycardia: >100 bpm\n'
                  '• Bradycardia: <60 bpm',
                  style: t.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                Text('Metabolic Rate', style: t.textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(
                  'Real-time estimate combines CO₂ and O₂ sensor data with heart rate and user details.\n\n'
                  'Compared to expected BMR to indicate low, normal, or high metabolism.',
                  style: t.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                Text('BMI (Body Mass Index)', style: t.textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(
                  'Calculated using height and weight:\n'
                  '• Underweight: BMI < 18.5\n'
                  '• Normal: 18.5 ≤ BMI < 24.9\n'
                  '• Overweight: 25 ≤ BMI < 29.9\n'
                  '• Obese: BMI ≥ 30',
                  style: t.textTheme.bodyMedium,
                ),
              ],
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
}
