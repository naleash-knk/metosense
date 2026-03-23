import 'package:flutter/material.dart';
import 'package:metosense/screens/dashboards/reference_ranges.dart';

enum MetabolismStatus { low, normal, high, unknown }

class MetabolismResult {
	final double metabolicRateKcalPerDay;
	final double bmrKcalPerDay;
	final MetabolismStatus status;

	const MetabolismResult({
		required this.metabolicRateKcalPerDay,
		required this.bmrKcalPerDay,
		required this.status,
	});
}

class MetabolismCalculator {
	static double? metabolicRateFromSensors({
		required double? vo2Percent,
		required int? vco2Ppm,
		required int? heartRateBpm,
		required String gender,
		required int ageYears,
		required int heightCm,
		required int weightKg,
		double ventilationLPerMin = 8.0,
	}) {
		final gasRate = metabolicRateFromVo2Vco2(
			vo2Percent: vo2Percent,
			vco2Ppm: vco2Ppm,
			ventilationLPerMin: ventilationLPerMin,
		);

		final bmr = bmrMifflinStJeor(
			gender: gender,
			ageYears: ageYears,
			heightCm: heightCm,
			weightKg: weightKg,
		);

		if (gasRate == null && bmr == null) return null;

		final hrFactor = _heartRateFactor(
			heartRateBpm: heartRateBpm,
			ageYears: ageYears,
		);

		final baseRate = gasRate ?? bmr!;
		final adjusted = baseRate * hrFactor;

		if (gasRate != null && bmr != null) {
			final blended = (adjusted * 0.75) + (bmr * 0.25);
			return blended.isFinite && blended > 0 ? blended : null;
		}

		return adjusted.isFinite && adjusted > 0 ? adjusted : null;
	}

	static double _heartRateFactor({
		required int? heartRateBpm,
		required int ageYears,
	}) {
		if (heartRateBpm == null || heartRateBpm <= 0) return 1.0;

		final maxHr = 208 - (0.7 * ageYears);
		if (maxHr <= 0) return 1.0;

		final ratio = (heartRateBpm / maxHr).clamp(0.35, 1.2);
		return 0.75 + (ratio * 0.5);
	}

	static double? metabolicRateFromBmr({
		required String gender,
		required int ageYears,
		required int heightCm,
		required int weightKg,
		double activityFactor = 1.2,
	}) {
		final bmr = bmrMifflinStJeor(
			gender: gender,
			ageYears: ageYears,
			heightCm: heightCm,
			weightKg: weightKg,
		);
		if (bmr == null || activityFactor <= 0) return null;
		final tdee = bmr * activityFactor;
		return tdee.isFinite && tdee > 0 ? tdee : null;
	}

	static double? metabolicRateFromVo2Vco2({
		required double? vo2Percent,
		required int? vco2Ppm,
		double ventilationLPerMin = 8.0,
	}) {
		if (vo2Percent == null || vco2Ppm == null) return null;
		if (ventilationLPerMin <= 0) return null;
		if (vo2Percent <= 0 || vo2Percent > 100) return null;
		if (vco2Ppm <= 0) return null;

		final vo2Fraction = vo2Percent / 100.0;
		final vco2Fraction = vco2Ppm / 1000000.0;

		final vo2LPerMin = ventilationLPerMin * vo2Fraction;
		final vco2LPerMin = ventilationLPerMin * vco2Fraction;
		if (vo2LPerMin <= 0 || vco2LPerMin <= 0) return null;

		final kcalPerMin = (3.941 * vo2LPerMin) + (1.106 * vco2LPerMin);
		final kcalPerDay = kcalPerMin * 60.0 * 24.0;
		return kcalPerDay.isFinite && kcalPerDay > 0 ? kcalPerDay : null;
	}

	static double? bmrMifflinStJeor({
		required String gender,
		required int ageYears,
		required int heightCm,
		required int weightKg,
	}) {
		if (ageYears <= 0 || heightCm <= 0 || weightKg <= 0) return null;

		final g = gender.trim().toLowerCase();
		final isMale = g == 'male' || g == 'm';
		final isFemale = g == 'female' || g == 'f';
		if (!isMale && !isFemale) return null;

		final base = (10.0 * weightKg) + (6.25 * heightCm) - (5.0 * ageYears);
		return isMale ? (base + 5.0) : (base - 161.0);
	}

	static MetabolismResult calculate({
		required String gender,
		required int ageYears,
		required int heightCm,
		required int weightKg,
		required double? metabolicRateKcalPerDay,
	}) {
		final bmr = bmrMifflinStJeor(
			gender: gender,
			ageYears: ageYears,
			heightCm: heightCm,
			weightKg: weightKg,
		);

		final mr = metabolicRateKcalPerDay;
		if (bmr == null || mr == null || mr <= 0) {
			return MetabolismResult(
				metabolicRateKcalPerDay: mr ?? 0,
				bmrKcalPerDay: bmr ?? 0,
				status: MetabolismStatus.unknown,
			);
		}

		if ((mr - bmr).abs() < 0.5) {
			return MetabolismResult(
				metabolicRateKcalPerDay: mr,
				bmrKcalPerDay: bmr,
				status: MetabolismStatus.unknown,
			);
		}

		final ratio = mr / bmr;
		final status = ratio < 0.9
				? MetabolismStatus.low
				: (ratio <= 1.1 ? MetabolismStatus.normal : MetabolismStatus.high);

		return MetabolismResult(
			metabolicRateKcalPerDay: mr,
			bmrKcalPerDay: bmr,
			status: status,
		);
	}
}

class MetabolismCard extends StatelessWidget {
	final int ageYears;
	final String gender;
	final int heightCm;
	final int weightKg;

	final double? metabolicRateKcalPerDay;

	const MetabolismCard({
		super.key,
		required this.ageYears,
		required this.gender,
		required this.heightCm,
		required this.weightKg,
		required this.metabolicRateKcalPerDay,
	});

	String _statusText(MetabolismStatus status) {
		switch (status) {
			case MetabolismStatus.low:
				return 'Low';
			case MetabolismStatus.normal:
				return 'Normal';
			case MetabolismStatus.high:
				return 'High';
			case MetabolismStatus.unknown:
				return '—';
		}
	}

	@override
	Widget build(BuildContext context) {
		final t = Theme.of(context);
		final c = t.colorScheme;

		final result = MetabolismCalculator.calculate(
			gender: gender,
			ageYears: ageYears,
			heightCm: heightCm,
			weightKg: weightKg,
			metabolicRateKcalPerDay: metabolicRateKcalPerDay,
		);

		final titleStyle = t.textTheme.titleMedium?.copyWith(
			fontWeight: FontWeight.w700,
		);

		final labelStyle = t.textTheme.bodyMedium?.copyWith(
			color: c.onSurfaceVariant,
		);

		final valueStyle = t.textTheme.titleLarge?.copyWith(
			fontWeight: FontWeight.w800,
		);

		final status = _statusText(result.status);

		return Card(
			elevation: 0,
			color: c.surface,
			shape: RoundedRectangleBorder(
				borderRadius: BorderRadius.circular(16),
				side: BorderSide(color: c.outlineVariant),
			),
			child: Padding(
				padding: const EdgeInsets.all(16),
				child: Column(
					crossAxisAlignment: CrossAxisAlignment.start,
					children: [
						Row(
							children: [
								Icon(Icons.local_fire_department, color: c.primary),
								const SizedBox(width: 8),
								Expanded(
									child: Text('Metabolic Rate', style: titleStyle),
								),
								IconButton(
									onPressed: () => ReferenceRanges.show(context),
									icon: const Icon(Icons.info_outline),
									tooltip: 'Reference ranges',
								),
							],
						),
						const SizedBox(height: 12),
						Row(
							children: [
								Expanded(
									child: Column(
										crossAxisAlignment: CrossAxisAlignment.start,
										children: [
											Text('Your rate', style: labelStyle),
											const SizedBox(height: 4),
											Text(
												result.metabolicRateKcalPerDay > 0
														? '${result.metabolicRateKcalPerDay.toStringAsFixed(0)} kcal/day'
														: '—',
												style: valueStyle,
											),
										],
									),
								),
								const SizedBox(width: 12),
								Expanded(
									child: Column(
										crossAxisAlignment: CrossAxisAlignment.start,
										children: [
											Text('Expected BMR', style: labelStyle),
											const SizedBox(height: 4),
											Text(
												result.bmrKcalPerDay > 0
														? '${result.bmrKcalPerDay.toStringAsFixed(0)} kcal/day'
														: '—',
												style: valueStyle,
											),
										],
									),
								),
							],
						),
						const SizedBox(height: 12),
						Row(
							children: [
								Text('Status: ', style: labelStyle),
								Text(
									status,
									style: t.textTheme.bodyMedium?.copyWith(
										fontWeight: FontWeight.w700,
										color: c.onSurface,
									),
								),
							],
						),
					],
				),
			),
		);
	}
}
