// lib/services/firebase_service.dart

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:cropguard/models/sensor_data.dart';

class FirebaseService {
  static bool isAvailable = false;
  static FirebaseDatabase? _database;

  static Future<void> initialize() async {
    if (kIsWeb) {
      // Web requires FirebaseOptions or generated firebase_options.dart.
      // If no web Firebase config exists, we fall back to demo data.
      _database = null;
      isAvailable = false;
      return;
    }

    try {
      await Firebase.initializeApp();
      _database = FirebaseDatabase.instance;
      isAvailable = true;
    } catch (error, stack) {
      isAvailable = false;
      _database = null;
      debugPrint('Firebase initialization failed: $error');
      debugPrint('$stack');
    }
  }

  static FirebaseDatabase get _db {
    if (!isAvailable || _database == null) {
      throw StateError('Firebase is not initialized.');
    }
    return _database!;
  }

  static final SensorData _demoLive = SensorData(
    uvIndex: 8.2,
    uvVoltage: 2.7,
    temperature: 31.4,
    humidity: 64.2,
    uvCategory: 'High',
    cropAction: 'Move plants to shade and mist leaves.',
    humidStatus: 'Slightly humid',
    tempStatus: 'Warm',
    alertActive: true,
    alertCount: 2,
    timestamp: DateTime.now(),
  );

  static final List<SensorData> _demoHistory = [
    SensorData(
      uvIndex: 8.2,
      uvVoltage: 2.7,
      temperature: 31.4,
      humidity: 64.2,
      uvCategory: 'High',
      cropAction: 'Move plants to shade and mist leaves.',
      humidStatus: 'Slightly humid',
      tempStatus: 'Warm',
      alertActive: true,
      alertCount: 2,
      timestamp: DateTime.now().subtract(const Duration(minutes: 1)),
    ),
    SensorData(
      uvIndex: 6.5,
      uvVoltage: 2.1,
      temperature: 29.0,
      humidity: 58.5,
      uvCategory: 'Moderate',
      cropAction: 'Normal care, monitor moisture.',
      humidStatus: 'Normal',
      tempStatus: 'Warm',
      alertActive: false,
      alertCount: 1,
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
    SensorData(
      uvIndex: 4.0,
      uvVoltage: 1.3,
      temperature: 26.8,
      humidity: 51.2,
      uvCategory: 'Low',
      cropAction: 'Great conditions for plant growth.',
      humidStatus: 'Normal',
      tempStatus: 'Comfortable',
      alertActive: false,
      alertCount: 1,
      timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
    ),
  ];

  static Stream<SensorData> liveData() {
    if (!isAvailable) {
      return Stream.value(_demoLive);
    }

    return _db.ref('/cropguard/latest').onValue.map((event) {
      if (event.snapshot.exists && event.snapshot.value != null) {
        return SensorData.fromMap(
          event.snapshot.value as Map<dynamic, dynamic>,
        );
      }
      return SensorData.empty();
    });
  }

  static Future<List<SensorData>> getHistory() async {
    if (!isAvailable) {
      return _demoHistory;
    }

    final snapshot = await _db.ref('/cropguard/history').limitToLast(20).get();

    if (!snapshot.exists || snapshot.value == null) return [];

    final map = snapshot.value as Map<dynamic, dynamic>;
    final list = map.values
        .map((v) => SensorData.fromMap(v as Map<dynamic, dynamic>))
        .toList();

    return list;
  }

  static Stream<List<SensorData>> liveHistory() {
    if (!isAvailable) {
      return Stream.value(_demoHistory);
    }

    return _db.ref('/cropguard/history').limitToLast(10).onValue.map((event) {
      if (!event.snapshot.exists || event.snapshot.value == null) return [];
      final map = event.snapshot.value as Map<dynamic, dynamic>;
      return map.values
          .map((v) => SensorData.fromMap(v as Map<dynamic, dynamic>))
          .toList();
    });
  }

  static Future<void> clearHistory() async {
    if (!isAvailable) return;
    await _db.ref('/cropguard/history').remove();
  }

  static Stream<int> liveAlertCount() {
    if (!isAvailable) {
      final activeCount = _demoHistory.where((d) => d.alertActive).length;
      return Stream.value(activeCount);
    }

    return _db
        .ref('/cropguard/latest/alertCount')
        .onValue
        .map((e) => (e.snapshot.value ?? 0) as int);
  }
}
