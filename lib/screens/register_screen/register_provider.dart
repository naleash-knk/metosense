import 'package:flutter/material.dart';
import 'package:metosense/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RegisterProvider extends ChangeNotifier {
  int age = 0;
  int height = 0;
  int weight = 0;
  String name = '';
  String deviceId = '';
  String email = '';
  String password = '';
  bool isLoading = false;
  String? feedbackMessage;
  bool? registrationStored;
  String _gender = 'Male'; 
  String get gender => _gender;
  int get genderCode => _gender == 'Male' ? 1 : 0;

  void setAge(int value) {
    age = value;
    notifyListeners();
  }

  void setHeight(int value) {
    height = value;
    notifyListeners();
  }

  void setWeight(int value) {
    weight = value;
    notifyListeners();
  }

  void setName(String value) {
    name = value;
  }

  void setDeviceId(String value) {
    deviceId = value;
  }

  void setEmail(String value) {
    email = value;
  }

  void setPassword(String value) {
    password = value;
  }

  void setGender(String value) {
    if (value != 'Male' && value != 'Female') return;
    _gender = value;
    notifyListeners();
  }

  void clearFeedback() {
    feedbackMessage = null;
    registrationStored = null;
    notifyListeners();
  }

  Future<void> register() async {
    if (isLoading) return;

    isLoading = true;
    feedbackMessage = null;
    registrationStored = null;
    notifyListeners();

    try {
      await AuthService().register(
        email: email,
        password: password,
        deviceId: deviceId,
        name: name,
        age: age,
        height: height,
        weight: weight,
        gender: _gender,
      );
      registrationStored = true;
      feedbackMessage = 'Registered successfully';
    } catch (e) {
      registrationStored = false;
      final msg = e.toString();
      if (msg.contains('Device already registered')) {
        feedbackMessage = 'Device already registered';
      } else if (msg.contains('Device not available')) {
        feedbackMessage = 'Device not available';
      } else if (msg.contains('email-already-in-use')) {
        feedbackMessage = 'Email already in use';
      } else {
        feedbackMessage = 'Registration failed. Please try again.';
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> login() async {
    if (isLoading) return;

    isLoading = true;
    feedbackMessage = null;
    registrationStored = null;
    notifyListeners();

    try {
      final userData = await AuthService().login(
        password: password,
        deviceId: deviceId,
      );

      setUserData(
        name: userData['name'],
        email: userData['email'],
        deviceId: userData['deviceId'],
        gender: userData['gender'],
        age: userData['age'],
        height: userData['height'],
        weight: userData['weight'],
      );

      registrationStored = true;
      feedbackMessage = 'Logged in successfully';
    } on FirebaseAuthException catch (e) {
      registrationStored = false;
      switch (e.code) {
        case 'wrong-password':
        case 'invalid-credential':
          feedbackMessage = 'Incorrect password';
          break;
        case 'user-not-found':
          feedbackMessage = 'Account not found';
          break;
        case 'user-disabled':
          feedbackMessage = 'Account disabled';
          break;
        case 'too-many-requests':
          feedbackMessage = 'Too many attempts. Try again later.';
          break;
        case 'network-request-failed':
          feedbackMessage = 'Network error. Check your connection.';
          break;
        default:
          feedbackMessage = 'Login failed. Please try again.';
      }
    } catch (e) {
      registrationStored = false;
      if (e.toString().contains('Device ID not found')) {
        feedbackMessage = 'Device ID not found';
      } else {
        feedbackMessage = 'Login failed. Please try again.';
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> initializeFromAuth() async {
    if (isLoading) return;
    isLoading = true;
    notifyListeners();

    try {
      final profile = await AuthService().getCurrentUserProfile();
      if (profile == null) return;

      setUserData(
        name: profile['name'] as String? ?? '',
        email: profile['email'] as String? ?? '',
        deviceId: profile['deviceId'] as String? ?? '',
        gender: profile['gender'] as String? ?? 'Male',
        age: profile['age'] as int? ?? 0,
        height: profile['height'] as int? ?? 0,
        weight: profile['weight'] as int? ?? 0,
      );
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void setUserData({
    required String name,
    required String email,
    required String deviceId,
    required int age,
    required int height,
    required int weight,
    required String gender
  }) {
    this.name = name;
    this.email = email;
    this.deviceId = deviceId;
    _gender =  gender;
    this.age = age;
    this.height = height;
    this.weight = weight;
    notifyListeners();
  }

  void clearUserData() {
    age = 0;
    height = 0;
    weight = 0;
    name = '';
    deviceId = '';
    _gender = 'Male';
    email = '';
    password = '';
    isLoading = false;
    feedbackMessage = null;
    registrationStored = null;
    notifyListeners();
  }
}
