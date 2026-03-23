import 'dart:io';
import 'dart:async';
import 'dart:convert'; // <-- add
import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'hivemq_mqtt_config.dart';
import '../screens/dashboards/live_sensor_readings.dart' hide MqttConnectionState;


class HiveMqttService {
  final HiveMqttConfig config;
  final LiveSensorReadings readings;

  MqttServerClient? _client;
  bool _connecting = false;


  final StreamController<String> _messageController =
      StreamController<String>.broadcast();

  Stream<String> get messages => _messageController.stream;

  HiveMqttService({
    required this.config,
    required this.readings,
  });

  bool get isConnected =>
      _client?.connectionStatus?.state ==
      MqttConnectionState.connected;

  Future<void> connect() async {
    if (_connecting || isConnected) return;
    _connecting = true;

    final clientId =
        'flutter_${DateTime.now().millisecondsSinceEpoch}';

    final client = MqttServerClient(
      HiveMqttConfig.host,
      clientId,
    );


    client.port = HiveMqttConfig.port;
    client.secure = true;
    client.securityContext = SecurityContext.defaultContext;

    client.keepAlivePeriod = 20;
    client.autoReconnect = true;
    client.resubscribeOnAutoReconnect = true;
    client.logging(on: false);

    client.onConnected = () {
      debugPrint('[MQTT] Connected');
    };

    client.onDisconnected = () {
      debugPrint('[MQTT] Disconnected');
    };

    client.connectionMessage = MqttConnectMessage()
        .authenticateAs(
          HiveMqttConfig.username,
          HiveMqttConfig.password,
        )
        .withClientIdentifier(clientId)
        .startClean()
        .withWillQos(MqttQos.atMostOnce);

    try {
      debugPrint('[MQTT] Connecting...');
      await client.connect();
    } catch (e) {
      debugPrint('[MQTT] Connection error: $e');
      client.disconnect();
      _connecting = false;
      rethrow;
    }

    if (client.connectionStatus?.state !=
        MqttConnectionState.connected) {
      _connecting = false;
      throw Exception('[MQTT] Connection failed');
    }

    _client = client;
    _connecting = false;

    _subscribe();
  }

  void _subscribe() {
    if (!isConnected) return;

    debugPrint('[MQTT] Subscribing to ${config.mqttTopic}');
    _client!.subscribe(
      config.mqttTopic,
      MqttQos.atMostOnce,
    );

    _client!.updates?.listen((events) {
      final msg = events.first.payload as MqttPublishMessage;
      final payload = MqttPublishPayload.bytesToStringAsString(
        msg.payload.message,
      );

      debugPrint('[MQTT] ${config.mqttTopic} → $payload');


      _messageController.add(payload);

      try {
        final decoded = jsonDecode(payload);
        if (decoded is! Map) return;

        final co2Num = decoded['co2'] as num?;
        final o2Num = decoded['o2'] as num?;
        final hrNum = decoded['heart_rate'] as num?;

        final int? co2 = co2Num?.round();
        final int? spo2 = o2Num?.round();
        final double? vo2Percent = o2Num?.toDouble();
        final int? heartRate = hrNum?.round();

        if (co2 != null) readings.co2 = co2;
        if (co2 != null) readings.vco2Ppm = co2;
        if (spo2 != null) readings.spo2 = spo2;
        if (vo2Percent != null) readings.vo2Percent = vo2Percent;
        if (heartRate != null) readings.heartRate = heartRate;

       
      } catch (e) {
        debugPrint('[MQTT] Payload parse error: $e');
      }
    });
  }

  Future<void> disconnect() async {
    try {
      _client?.disconnect();
    } catch (_) {}
    await _messageController.close();
    _client = null;
    _connecting = false;
  }
}
