import 'package:flutter/material.dart';
import 'package:metosense/auth_service.dart';
import 'package:metosense/main.dart';
import 'package:metosense/screens/dashboards/bmi_calculator_card.dart';
import 'package:metosense/screens/dashboards/heart_rate_calculator_card.dart';
import 'package:metosense/screens/dashboards/live_sensor_readings.dart';
import 'package:metosense/screens/dashboards/metabolism_card.dart';
import 'package:metosense/screens/dashboards/reference_ranges.dart';
import 'package:metosense/screens/register_screen/register_provider.dart';
import 'package:metosense/progress_indicators/indicator.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Widget _buildProfileDrawer(BuildContext context) {
    final t = Theme.of(context);
    final c = t.colorScheme;
    final provider = context.watch<RegisterProvider>();

    final isMale = provider.gender.toLowerCase() == 'male';
    final avatarIcon = isMale ? Icons.man : Icons.woman;
    final avatarBg = isMale ? c.primaryContainer : c.secondaryContainer;
    final avatarFg = isMale ? c.onPrimaryContainer : c.onSecondaryContainer;

    String displayOrDash(String value) {
      final trimmed = value.trim();
      return trimmed.isEmpty ? '—' : trimmed;
    }

    Future<void> editNumber({
      required String title,
      required int currentValue,
      required Future<void> Function(int value) onSave,
      int? min,
      int? max,
    }) async {
      final controller = TextEditingController(
        text: currentValue == 0 ? '' : currentValue.toString(),
      );
      final formKey = GlobalKey<FormState>();

      final result = await showDialog<int>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text(title),
            content: Form(
              key: formKey,
              child: TextFormField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: 'Enter a number',
                ),
                validator: (value) {
                  final v = value?.trim() ?? '';
                  if (v.isEmpty) return 'Required';
                  final parsed = int.tryParse(v);
                  if (parsed == null) return 'Invalid number';
                  if (min != null && parsed < min) return 'Min $min';
                  if (max != null && parsed > max) return 'Max $max';
                  return null;
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  if (!(formKey.currentState?.validate() ?? false)) return;
                  final parsed = int.parse(controller.text.trim());
                  Navigator.of(dialogContext).pop(parsed);
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      );

      if (result == null) return;
      await onSave(result);
    }

    Widget row({
      required String label,
      required String value,
      VoidCallback? onEdit,
    }) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Text(
                label,
                style: t.textTheme.bodyMedium?.copyWith(
                  color: c.onSurfaceVariant,
                ),
              ),
            ),
            Expanded(
              flex: 4,
              child: Text(
                value,
                style: t.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (onEdit != null) ...[
              const SizedBox(width: 8),
              IconButton(
                onPressed: onEdit,
                icon: const Icon(Icons.edit),
                tooltip: 'Edit',
              ),
            ],
          ],
        ),
      );
    }

    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: avatarBg,
                    foregroundColor: avatarFg,
                    radius: 28,
                    child: Icon(avatarIcon, size: 32),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayOrDash(provider.name),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.close),
                    tooltip: 'Close',
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: c.outlineVariant),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: const Text('Reference Ranges'),
                    onTap: () {
                      Navigator.of(context).maybePop();
                      ReferenceRanges.show(context);
                    },
                  ),
                  Divider(height: 1),
                  row(label: 'Email', value: displayOrDash(provider.email)),
                  row(label: 'Gender', value: displayOrDash(provider.gender)),
                  row(label: 'Device ID', value: displayOrDash(provider.deviceId)),
                  row(
                    label: 'Age',
                    value: provider.age == 0 ? '—' : '${provider.age}',
                    onEdit: () => editNumber(
                      title: 'Update age',
                      currentValue: provider.age,
                      min: 1,
                      max: 120,
                      onSave: (v) async {
                        final notifier = context.read<RegisterProvider>();
                        final messenger = ScaffoldMessenger.of(context);
                        final previous = provider.age;
                        notifier.setAge(v);
                        try {
                          await AuthService().updateUserVitals(
                            age: v,
                            height: provider.height,
                            weight: provider.weight,
                          );
                        } catch (e) {
                          notifier.setAge(previous);
                          if (!mounted) return;
                          messenger.showSnackBar(
                            SnackBar(
                              content:
                                  Text('Failed to update age: ${e.toString()}'),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                  row(
                    label: 'Height',
                    value: provider.height == 0 ? '—' : '${provider.height}',
                    onEdit: () => editNumber(
                      title: 'Update height',
                      currentValue: provider.height,
                      min: 50,
                      max: 250,
                      onSave: (v) async {
                        final notifier = context.read<RegisterProvider>();
                        final messenger = ScaffoldMessenger.of(context);
                        final previous = provider.height;
                        notifier.setHeight(v);
                        try {
                          await AuthService().updateUserVitals(
                            age: provider.age,
                            height: v,
                            weight: provider.weight,
                          );
                        } catch (e) {
                          notifier.setHeight(previous);
                          if (!mounted) return;
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                'Failed to update height: ${e.toString()}',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                  row(
                    label: 'Weight',
                    value: provider.weight == 0 ? '—' : '${provider.weight}',
                    onEdit: () => editNumber(
                      title: 'Update weight',
                      currentValue: provider.weight,
                      min: 1,
                      max: 300,
                      onSave: (v) async {
                        final notifier = context.read<RegisterProvider>();
                        final messenger = ScaffoldMessenger.of(context);
                        final previous = provider.weight;
                        notifier.setWeight(v);
                        try {
                          await AuthService().updateUserVitals(
                            age: provider.age,
                            height: provider.height,
                            weight: v,
                          );
                        } catch (e) {
                          notifier.setWeight(previous);
                          if (!mounted) return;
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                'Failed to update weight: ${e.toString()}',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: FilledButton.icon(
                onPressed: _confirmAndLogout,
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logout() async {
    try {
      final authService = AuthService();
      final provider = Provider.of<RegisterProvider>(context, listen: false);

      await authService.signOut();
      provider.clearUserData();

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => Indicator(path: '/welcome')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Logout failed: $e')));
    }
  }

  Future<void> _confirmAndLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text(
            'Do you want to logout your account from this device?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('No'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Yes'),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true) {
      await _logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final provider = context.watch<RegisterProvider>();
    final readings = context.watch<LiveSensorReadings>();
    return Scaffold(
      drawer: _buildProfileDrawer(context),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Builder(
                        builder: (context) {
                          return IconButton(
                            icon: const Icon(Icons.menu),
                            tooltip: 'Menu',
                            onPressed: () => Scaffold.of(context).openDrawer(),
                          );
                        },
                      ),
                      Image.asset('assets/icons/app_icon.png', width: 64),
                      IconButton(
                        icon: Icon(
                          t.brightness == Brightness.dark
                              ? Icons.light_mode
                              : Icons.dark_mode,
                        ),
                        onPressed: () {
                          final newTheme = t.brightness == Brightness.dark
                              ? ThemeMode.light
                              : ThemeMode.dark;
                          MyApp.of(context).setThemeMode(newTheme);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: BmiCalculatorCard(
                    age: provider.age,
                    heightCm: provider.height,
                    weightKg: provider.weight,
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: MetabolismCard(
                    ageYears: provider.age,
                    gender: provider.gender,
                    heightCm: provider.height,
                    weightKg: provider.weight,
                    // Sensor + heart rate + user profile estimate.
                    metabolicRateKcalPerDay:
                        MetabolismCalculator.metabolicRateFromSensors(
                      vo2Percent: readings.vo2Percent,
                      vco2Ppm: readings.vco2Ppm,
                      heartRateBpm: readings.heartRate,
                      gender: provider.gender,
                      ageYears: provider.age,
                      heightCm: provider.height,
                      weightKg: provider.weight,
                      ventilationLPerMin: 8.0,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: HeartRateSpo2Card(
                    heartRateBpm: readings.heartRate,
                    spo2Percent: readings.spo2,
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
