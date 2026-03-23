import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<Map<String, dynamic>?> getCurrentUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final doc = await _db.collection('users').doc(user.uid).get();
    if (!doc.exists) return null;

    final data = doc.data();
    if (data == null) return null;

    return {
      'uid': user.uid,
      'name': data['name'] ?? '',
      'email': data['email'] ?? '',
      'deviceId': data['deviceId'] ?? '',
      'gender': data['gender'] ?? 'Male',
      'age': (data['age'] as num?)?.toInt() ?? 0,
      'height': (data['height'] as num?)?.toInt() ?? 0,
      'weight': (data['weight'] as num?)?.toInt() ?? 0,
    };
  }

  Future<void> updateUserVitals({
    required int age,
    required int height,
    required int weight,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('Not authenticated');
    }

    await _db.collection('users').doc(user.uid).update({
      'age': age,
      'height': height,
      'weight': weight,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<bool> isDeviceIdRegistered(String deviceId) async {
    final query = await _db
        .collection('users')
        .where('deviceId', isEqualTo: deviceId)
        .limit(1)
        .get();
    return query.docs.isNotEmpty;
  }

  Future<bool> isDeviceAvailable(String deviceId) async {
    final query = await _db
        .collection('devices')
        .where('deviceId', isEqualTo: deviceId)
        .limit(1)
        .get();
    return query.docs.isNotEmpty;
  }

  Future<User?> register({
    required String email,
    required String password,
    required String deviceId,
    required String name,
    required int age,
    required int height,
    required int weight, 
    required String gender,
  }) async {
    try {
      final deviceExist = await isDeviceAvailable(deviceId);
      final alreadyRegistered = await isDeviceIdRegistered(deviceId);
      if (!deviceExist) {
        throw Exception('Device not available');
      }
      if (alreadyRegistered) {
        throw Exception('Device already registered');
      }

      UserCredential cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await _db.collection('users').doc(cred.user!.uid).set({
        'name': name,
        'deviceId': deviceId,
        'email': email,
        'password': password,
        'uid': cred.user!.uid,
        'age': age,
        'height': height,
        'weight': weight,
        'gender': gender,
        'createdAt': DateTime.now(),
      });
      return cred.user;
    } catch (e) {
      rethrow;
    }
  }

   Future<Map<String, dynamic>> login({
    required String deviceId,
    required String password,
  }) async {
    try {
      final query = await _db
          .collection('users')
          .where('deviceId', isEqualTo: deviceId)
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        throw Exception('Device ID not found');
      }

      final userDoc = query.docs.first;
      final userData = userDoc.data();

      UserCredential cred = await _auth.signInWithEmailAndPassword(
        email: userData['email'],
        password: password,
      );

      return {
        'uid': cred.user!.uid,
        'name': userData['name'],
        'email': userData['email'],
        'deviceId': userData['deviceId'],
        'gender': userData['gender'],
        'age': userData['age'],
        'height': userData['height'],
        'weight': userData['weight'],
      };

    } catch (e) {
      rethrow;
    }
  }
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
