import 'dart:ui';

import 'package:flutter/material.dart';

@immutable
class MedicalLoaderTheme extends ThemeExtension<MedicalLoaderTheme> {
  final Color primary;
  final Color background;
  final double strokeWidth;
  final double pulseSize;

  const MedicalLoaderTheme({
    required this.primary,
    required this.background,
    required this.strokeWidth,
    required this.pulseSize,
  });

  @override
  MedicalLoaderTheme copyWith({
    Color? primary,
    Color? background,
    double? strokeWidth,
    double? pulseSize,
  }) {
    return MedicalLoaderTheme(
      primary: primary ?? this.primary,
      background: background ?? this.background,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      pulseSize: pulseSize ?? this.pulseSize,
    );
  }

  @override
  MedicalLoaderTheme lerp(
    ThemeExtension<MedicalLoaderTheme>? other,
    double t,
  ) {
    if (other is! MedicalLoaderTheme) return this;
    return MedicalLoaderTheme(
      primary: Color.lerp(primary, other.primary, t)!,
      background: Color.lerp(background, other.background, t)!,
      strokeWidth: lerpDouble(strokeWidth, other.strokeWidth, t)!,
      pulseSize: lerpDouble(pulseSize, other.pulseSize, t)!,
    );
  }
}
