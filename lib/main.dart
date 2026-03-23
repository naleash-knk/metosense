import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:metosense/mqtt/hivemq_mqtt_config.dart';
import 'package:metosense/mqtt/hivemq_mqtt_service.dart';
import 'package:metosense/progress_indicators/indicator.dart';
import 'package:metosense/screens/dashboards/dashboard_screen.dart';
import 'package:metosense/screens/dashboards/live_sensor_readings.dart';
import 'package:metosense/screens/register_screen/login_screen.dart';
import 'package:metosense/screens/register_screen/register_provider.dart';
import 'package:metosense/screens/register_screen/register_screen_slide.dart';
import 'package:metosense/screens/welcome_screen/welcome_screen.dart';
import 'package:metosense/theme_data.dart';
import 'package:provider/provider.dart';

abstract class MyAppController {
  void setThemeMode(ThemeMode themeMode);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  final registerProvider = RegisterProvider();
  if (FirebaseAuth.instance.currentUser != null) {
    await registerProvider.initializeFromAuth();
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => registerProvider),
        ChangeNotifierProvider(create: (_) => LiveSensorReadings()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  static MyAppController of(BuildContext context) {
    return context.findAncestorStateOfType<_MyAppState>()!;
  }

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> implements MyAppController {
  late ThemeMode _themeMode = ThemeMode.system;
  HiveMqttService? _mqtt;
  String? _mqttDeviceId;

  @override
  void setThemeMode(ThemeMode themeMode) {
    setState(() {
      _themeMode = themeMode;
    });
  }

  Future<void> connectMqttForCurrentDeviceId(BuildContext context) async {
    final deviceId = context.read<RegisterProvider>().deviceId.trim();
    final readings = context.read<LiveSensorReadings>();
    if (deviceId.isEmpty) {
      debugPrint('[MQTT] Connect skipped: empty deviceId');
      return;
    }

    readings.setConnectionState(MqttConnectionState.connecting);

    final resolvedTopic = hiveMqttAppConfig.mqttTopic.replaceAll('{deviceId}', deviceId);

    if (_mqtt != null && _mqttDeviceId != null && _mqttDeviceId == deviceId) {
      try {
        await _mqtt!.connect();
        readings.setConnectionState(MqttConnectionState.connected);
      } catch (e, st) {
        debugPrint('[MQTT] Connect error: $e');
        debugPrint(st.toString());
        readings.setConnectionState(MqttConnectionState.error);
      }
      return;
    }


    try {
      await _mqtt?.disconnect();
    } catch (e, st) {
      debugPrint('[MQTT] Disconnect error: $e');
      debugPrint(st.toString());
    }

    _mqttDeviceId = deviceId;
    _mqtt = HiveMqttService(
      config: HiveMqttConfig(topic: resolvedTopic),
      readings: readings,
    );

    debugPrint('[MQTT] Connecting for deviceId=$deviceId topic=${_mqtt!.config.mqttTopic}');
    try {
      await _mqtt!.connect();
      readings.setConnectionState(MqttConnectionState.connected);
    } catch (e, st) {
      debugPrint('[MQTT] Connect error: $e');
      debugPrint(st.toString());
      readings.setConnectionState(MqttConnectionState.error);
    }
  }

  Future<void> disconnectMqtt() async {

    final readings = context.read<LiveSensorReadings>();
    try {
      await _mqtt?.disconnect();
      readings.setConnectionState(MqttConnectionState.disconnected);
    } catch (e, st) {
      debugPrint('[MQTT] Disconnect error: $e');
      debugPrint(st.toString());
      readings.setConnectionState(MqttConnectionState.error);
    }
  }

  @override
  void dispose() {
    _mqtt?.disconnect();
    super.dispose();
  }

  String _initialPath() {
    final user = FirebaseAuth.instance.currentUser;
    return user == null ? '/welcome' : '/dashboard';
  }

  @override
  Widget build(BuildContext context) {
    final initialPath = _initialPath();

    return MaterialApp(
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: _themeMode,

      home: Indicator(path: initialPath),

      routes: {
        '/welcome': (context) => const WelcomeSliderScreen(),
        '/register': (context) => const RegisterScreenSlide(),
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const DashboardScreen(),
      },
    );
  }
}