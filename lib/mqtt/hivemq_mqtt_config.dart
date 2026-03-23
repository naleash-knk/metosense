class HiveMqttConfig {
  final String mqttTopic;

  static const String host =
      'f15cd2398019455b8041c78bdb51ed7f.s1.eu.hivemq.cloud';
  static const int port = 8883;

  static const String username = 'metosense';
  static const String password = 'Meto@123';

  HiveMqttConfig({required String topic}) : mqttTopic = topic;
}

final hiveMqttAppConfig = HiveMqttConfig(
  topic: 'metosense/{deviceId}',
);
