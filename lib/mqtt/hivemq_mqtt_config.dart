class HiveMqttConfig {
  final String mqttTopic;

  static const String host =
      '';
  static const int port = 8883;

  static const String username = '';
  static const String password = '';

  HiveMqttConfig({required String topic}) : mqttTopic = topic;
}

final hiveMqttAppConfig = HiveMqttConfig(
  topic: 'metosense/{deviceId}',
);
