import 'package:flutter/material.dart';
import 'package:metosense/main.dart';
import 'package:metosense/screens/dashboards/live_sensor_readings.dart';
import 'package:metosense/screens/dashboards/reference_ranges.dart';
import 'package:provider/provider.dart';

class HeartRateSpo2Card extends StatefulWidget {
	const HeartRateSpo2Card({
		super.key,
		required this.heartRateBpm,
		required this.spo2Percent,
	});

	final int? heartRateBpm;
	final int? spo2Percent;

	@override
	State<HeartRateSpo2Card> createState() => _HeartRateSpo2CardState();
}

class _HeartRateSpo2CardState extends State<HeartRateSpo2Card>
		with SingleTickerProviderStateMixin {
	late final AnimationController _controller;
	late Animation<double> _hrT;
	late Animation<double> _spo2T;

	int? _lastHr;
	int? _lastSpo2;

	@override
	void initState() {
		super.initState();
		_controller = AnimationController(
			vsync: this,
			duration: const Duration(milliseconds: 650),
		);

		_lastHr = widget.heartRateBpm;
		_lastSpo2 = widget.spo2Percent;
		_hrT = AlwaysStoppedAnimation(_hrToT(widget.heartRateBpm));
		_spo2T = AlwaysStoppedAnimation(_spo2ToT(widget.spo2Percent));
	}

	@override
	void didUpdateWidget(covariant HeartRateSpo2Card oldWidget) {
		super.didUpdateWidget(oldWidget);

		final nextHr = widget.heartRateBpm;
		final nextSpo2 = widget.spo2Percent;

		final changed = nextHr != _lastHr || nextSpo2 != _lastSpo2;
		if (!changed) return;

		_controller.stop();
		_controller.value = 0;

		_hrT = Tween<double>(
			begin: _hrToT(_lastHr),
			end: _hrToT(nextHr),
		).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

		_spo2T = Tween<double>(
			begin: _spo2ToT(_lastSpo2),
			end: _spo2ToT(nextSpo2),
		).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

		_lastHr = nextHr;
		_lastSpo2 = nextSpo2;
		_controller.forward();
	}

	@override
	void dispose() {
		_controller.dispose();
		super.dispose();
	}

	static const int _hrMin = 30;
	static const int _hrMax = 180;

	static const int _spo2Min = 80;
	static const int _spo2Max = 100;

	double _hrToT(int? hr) {
		if (hr == null) return 0;
		final clamped = hr.clamp(_hrMin, _hrMax);
		return (clamped - _hrMin) / (_hrMax - _hrMin);
	}

	double _spo2ToT(int? spo2) {
		if (spo2 == null) return 0;
		final clamped = spo2.clamp(_spo2Min, _spo2Max);
		return (clamped - _spo2Min) / (_spo2Max - _spo2Min);
	}

	_HrState _hrState(int? hr) {
		if (hr == null) return _HrState.unknown;
		if (hr < 60) return _HrState.brady;
		if (hr > 100) return _HrState.tachy;
		return _HrState.normal;
	}

	_Spo2State _spo2State(int? spo2) {
		if (spo2 == null) return _Spo2State.unknown;
		if (spo2 < 95) return _Spo2State.low;
		return _Spo2State.normal;
	}

	@override
	Widget build(BuildContext context) {
		final t = Theme.of(context);
		final c = t.colorScheme;
		final connectionState = context.watch<LiveSensorReadings>().connectionState;
		final isConnecting = connectionState == MqttConnectionState.connecting;
		final isConnected = connectionState == MqttConnectionState.connected;

		final hrState = _hrState(widget.heartRateBpm);
		final spo2State = _spo2State(widget.spo2Percent);

		final isAlert = hrState.isAlert || spo2State.isAlert;

		Future<void> toggleConnect() async {
			if (isConnecting) return;
			try {
				if (isConnected) {
					await (MyApp.of(context) as dynamic).disconnectMqtt();
				} else {
					await (MyApp.of(context) as dynamic)
							.connectMqttForCurrentDeviceId(context);
				}
			} catch (e, st) {
				debugPrint('[MQTT] Card toggle error: $e');
				debugPrint(st.toString());
			}
		}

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
										'Heart Rate & SpO₂',
										style: t.textTheme.titleLarge?.copyWith(
											fontWeight: FontWeight.w700,
										),
									),
								),
								IconButton(
									onPressed: () => ReferenceRanges.show(context),
									icon: const Icon(Icons.info_outline),
									tooltip: 'Reference ranges',
								),
								const SizedBox(width: 8),
								FilledButton.tonal(
									style: isConnected
											? FilledButton.styleFrom(
													backgroundColor: c.error,
													foregroundColor: c.onError,
											)
											: null,
									onPressed: toggleConnect,
									child: Row(
										mainAxisSize: MainAxisSize.min,
										children: [
											if (isConnecting) ...[
												SizedBox(
													height: 16,
													width: 16,
													child: CircularProgressIndicator(
														strokeWidth: 2.2,
													),
												),
												const SizedBox(width: 8),
											],
											Text(isConnected ? 'Disconnect' : 'Connect'),
										],
									),
								),
								if (isAlert)
									Container(
										padding:
												const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
										decoration: BoxDecoration(
											color: c.errorContainer.withAlpha(160),
											borderRadius: BorderRadius.circular(999),
											border: Border.all(color: c.outlineVariant),
										),
										child: Text(
											'ALERT',
											style: t.textTheme.labelLarge?.copyWith(
												color: c.onErrorContainer,
												fontWeight: FontWeight.w900,
											),
										),
									),
							],
						),
						const SizedBox(height: 12),
						Row(
							children: [
								Expanded(
									child: _MetricPanel(
										title: 'HR',
										valueText: widget.heartRateBpm == null
												? '—'
												: '${widget.heartRateBpm} bpm',
										badgeText: hrState.label,
										badgeColor: hrState.badgeColor(context),
										meter: AnimatedBuilder(
											animation: _controller,
											builder: (context, _) {
						return _LinearGauge(
							tValue: _hrT.value,
							minLabel: '$_hrMin',
							maxLabel: '$_hrMax',
              valueLabel: widget.heartRateBpm == null
                  ? '—'
                  : '${widget.heartRateBpm} bpm-hr',
              valueLabelColor: hrState.meterColor(context),
							color: hrState.meterColor(context),

							trackColor: c.outlineVariant,
						);
											},
										),
									),
								),
								const SizedBox(width: 12),
								Expanded(
									child: _MetricPanel(
										title: 'SpO₂',
										valueText: widget.spo2Percent == null
												? '—'
												: '${widget.spo2Percent} %',
										badgeText: spo2State.label,
										badgeColor: spo2State.badgeColor(context),
										meter: AnimatedBuilder(
											animation: _controller,
											builder: (context, _) {
												return _LinearGauge(
													tValue: _spo2T.value,
													minLabel: '0%',
													maxLabel: '100%',
                          valueLabel: widget.spo2Percent == null
                              ? '—'
                              : '${widget.spo2Percent}% spo2',
                          valueLabelColor: spo2State.meterColor(context),
													color: spo2State.meterColor(context),
													trackColor: c.outlineVariant,
												);
											},
										),
									),
								),
							],
						),
						const SizedBox(height: 10),
						Text(
							'SpO₂ normal: 95–100% • Resting HR: 60–100 bpm',
							style: t.textTheme.bodySmall?.copyWith(
								color: c.onSurfaceVariant,
								fontWeight: FontWeight.w600,
							),
						),
					],
				),
			),
		);
	}
}

class _MetricPanel extends StatelessWidget {
	const _MetricPanel({
		required this.title,
		required this.valueText,
		required this.badgeText,
		required this.badgeColor,
		required this.meter,
	});

	final String title;
	final String valueText;
	final String badgeText;
	final Color badgeColor;
	final Widget meter;

	@override
	Widget build(BuildContext context) {
		final t = Theme.of(context);
		final c = t.colorScheme;

		return Container(
			padding: const EdgeInsets.all(12),
			decoration: BoxDecoration(
				color: c.surfaceContainerHighest.withAlpha(120),
				borderRadius: BorderRadius.circular(16),
				border: Border.all(color: c.outlineVariant),
			),
			child: Column(
				crossAxisAlignment: CrossAxisAlignment.start,
				children: [
					Row(
						children: [
							Text(
								title,
								style: t.textTheme.labelLarge?.copyWith(
									fontWeight: FontWeight.w800,
									color: c.onSurface,
								),
							),
							const Spacer(),
							Container(
								padding:
										const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
								decoration: BoxDecoration(
									color: badgeColor.withAlpha(28),
									borderRadius: BorderRadius.circular(999),
									border: Border.all(color: c.outlineVariant),
								),
								child: Text(
									badgeText,
									style: t.textTheme.labelMedium?.copyWith(
										fontWeight: FontWeight.w800,
										color: c.onSurface,
									),
								),
							),
						],
					),
					const SizedBox(height: 10),
					SizedBox(height: 92, child: Center(child: meter)),
					const SizedBox(height: 8),
					Text(
						valueText,
						style: t.textTheme.titleMedium?.copyWith(
							fontWeight: FontWeight.w900,
						),
					),
				],
			),
		);
	}
}

class _LinearGauge extends StatelessWidget {
	const _LinearGauge({
		required this.tValue,
		required this.minLabel,
		required this.valueLabel,
		this.valueLabelColor,
		required this.maxLabel,
		required this.color,
		required this.trackColor,
	});

	final double tValue;
	final String minLabel;
	final String valueLabel;
	final Color? valueLabelColor;
	final String maxLabel;
	final Color color;
	final Color trackColor;

	@override
	Widget build(BuildContext context) {
		final t = Theme.of(context);
		final c = t.colorScheme;

		final clamped = tValue.clamp(0.0, 1.0);

		return Column(
			mainAxisSize: MainAxisSize.min,
			children: [
				SizedBox(
					height: 14,
					child: ClipRRect(
						borderRadius: BorderRadius.circular(999),
						child: Stack(
							fit: StackFit.expand,
							children: [
								DecoratedBox(
									decoration: BoxDecoration(color: trackColor),
								),
								FractionallySizedBox(
									alignment: Alignment.centerLeft,
									widthFactor: clamped,
									child: DecoratedBox(
										decoration: BoxDecoration(color: color),
									),
								),
							],
						),
					),
				),
				const SizedBox(height: 10),
				Row(
					children: [
						Text(minLabel,
							style: t.textTheme.labelSmall?.copyWith(
								color: c.onSurfaceVariant,
								fontWeight: FontWeight.w700,
							),
						),
						const Spacer(),
						Text(valueLabel,
							style: t.textTheme.labelSmall?.copyWith(
								color: valueLabelColor ?? c.onSurfaceVariant,
								fontWeight: FontWeight.w800,
							),
						),
						const Spacer(),
						Text(maxLabel,
							style: t.textTheme.labelSmall?.copyWith(
								color: c.onSurfaceVariant,
								fontWeight: FontWeight.w700,
							),
						),
					],
				),
			],
		);
	}
}

enum _HrState {
	unknown('—', false),
	normal('Normal', false),
	brady('Bradycardia', true),
	tachy('Tachycardia', true);

	const _HrState(this.label, this.isAlert);
	final String label;
	final bool isAlert;

	Color meterColor(BuildContext context) {
		final c = Theme.of(context).colorScheme;
		switch (this) {
			case _HrState.unknown:
				return c.outline;
			case _HrState.normal:
				return c.primary;
			case _HrState.brady:
				return c.tertiary;
			case _HrState.tachy:
				return c.error;
		}
	}

	Color badgeColor(BuildContext context) => meterColor(context);
}

enum _Spo2State {
	unknown('—', false),
	normal('Normal', false),
	low('Low', true);

	const _Spo2State(this.label, this.isAlert);
	final String label;
	final bool isAlert;

	Color meterColor(BuildContext context) {
		final c = Theme.of(context).colorScheme;
		switch (this) {
			case _Spo2State.unknown:
				return c.outline;
			case _Spo2State.normal:
				return c.primary;
			case _Spo2State.low:
				return c.error;
		}
	}

	Color badgeColor(BuildContext context) => meterColor(context);
}

