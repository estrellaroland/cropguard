// lib/models/sensor_data.dart

class SensorData {
  final double uvIndex;
  final double uvVoltage;
  final double temperature;
  final double humidity;
  final String uvCategory;
  final String cropAction;
  final String humidStatus;
  final String tempStatus;
  final bool alertActive;
  final int alertCount;
  final DateTime timestamp;

  SensorData({
    required this.uvIndex,
    required this.uvVoltage,
    required this.temperature,
    required this.humidity,
    required this.uvCategory,
    required this.cropAction,
    required this.humidStatus,
    required this.tempStatus,
    required this.alertActive,
    required this.alertCount,
    required this.timestamp,
  });

  factory SensorData.fromMap(Map<dynamic, dynamic> map) {
    return SensorData(
      uvIndex: (map['uvIndex'] ?? 0.0).toDouble(),
      uvVoltage: (map['uvVoltage'] ?? 0.0).toDouble(),
      temperature: (map['temperature'] ?? 0.0).toDouble(),
      humidity: (map['humidity'] ?? 0.0).toDouble(),
      uvCategory: map['uvCategory'] ?? 'Unknown',
      cropAction: map['cropAction'] ?? '--',
      humidStatus: map['humidStatus'] ?? '--',
      tempStatus: map['tempStatus'] ?? '--',
      alertActive: map['alertActive'] ?? false,
      alertCount: (map['alertCount'] ?? 0).toInt(),
      timestamp: DateTime.now(),
    );
  }

  static int uvColor(String category) {
    switch (category) {
      case 'Low':
        return 0xFF43A047;
      case 'Moderate':
        return 0xFFFDD835;
      case 'High':
        return 0xFFFFA726;
      case 'Very High':
        return 0xFFEF5350;
      case 'Extreme':
        return 0xFF8E24AA;
      default:
        return 0xFF9E9E9E;
    }
  }

  static String uvEmoji(String category) {
    switch (category) {
      case 'Low':
        return '✅';
      case 'Moderate':
        return '🟡';
      case 'High':
        return '🟠';
      case 'Very High':
        return '🔴';
      case 'Extreme':
        return '🟣';
      default:
        return '⚪';
    }
  }

  factory SensorData.empty() => SensorData(
        uvIndex: 0,
        uvVoltage: 0,
        temperature: 0,
        humidity: 0,
        uvCategory: 'Loading',
        cropAction: '--',
        humidStatus: '--',
        tempStatus: '--',
        alertActive: false,
        alertCount: 0,
        timestamp: DateTime.now(),
      );
}
