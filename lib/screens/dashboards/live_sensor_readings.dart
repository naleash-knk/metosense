import 'package:flutter/material.dart';

enum MqttConnectionState {
  disconnected,
  connecting,
  connected,
  error,
}

extension MqttConnectionStateLabel on MqttConnectionState {
  String get label {
    switch (this) {
      case MqttConnectionState.disconnected:
        return 'Disconnected';
      case MqttConnectionState.connecting:
        return 'Connecting…';
      case MqttConnectionState.connected:
        return 'Connected';
      case MqttConnectionState.error:
        return 'Error';
    }
  }
}

class LiveSensorReadings extends ChangeNotifier {
  int _heartRate = 0;
  int _spo2 = 0;
  double _vo2Percent = 0;
  int _vco2Ppm = 0;

  int get heartRate => _heartRate;
  int get spo2 => _spo2;
  int get co2 => _vco2Ppm;

  double get vo2Percent => _vo2Percent;
  int get vco2Ppm => _vco2Ppm;

  set heartRate(int value) {
    if (value == _heartRate) return;
    _heartRate = value;
    notifyListeners();
  }

  set spo2(int value) {
    if (value == _spo2) return;
    _spo2 = value;
    notifyListeners();
  }

  set co2(int value) {
    if (value == _vco2Ppm) return;
    _vco2Ppm = value;
    notifyListeners();
  }

  set vco2Ppm(int value) {
    if (value == _vco2Ppm) return;
    _vco2Ppm = value;
    notifyListeners();
  }

  set vo2Percent(double value) {
    if (value == _vo2Percent) return;
    _vo2Percent = value;
    notifyListeners();
  }

  MqttConnectionState connectionState =
      MqttConnectionState.disconnected;

  void update({
    required int heartRate,
    required int spo2,
    required int co2,
  }) {
    var changed = false;

    if (heartRate != _heartRate) {
      _heartRate = heartRate;
      changed = true;
    }
    if (spo2 != _spo2) {
      _spo2 = spo2;
      changed = true;
    }
    if (co2 != _vco2Ppm) {
      _vco2Ppm = co2;
      changed = true;
    }

    if (changed) notifyListeners();
  }

  void setConnectionState(MqttConnectionState state) {
    connectionState = state;
    notifyListeners();
  }

  bool get isConnected =>
      connectionState == MqttConnectionState.connected;
}
