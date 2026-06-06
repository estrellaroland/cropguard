// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cropguard/models/sensor_data.dart';
import 'package:cropguard/services/firebase_service.dart';
import 'package:cropguard/widgets/stat_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<SensorData>(
      stream: FirebaseService.liveData(),
      builder: (context, snapshot) {
        final data = snapshot.data ?? SensorData.empty();
        final isLoading = !snapshot.hasData;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Live farm telemetry',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              if (!FirebaseService.isAvailable)
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B3E1E),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF2E5E2F)),
                  ),
                  child: Text(
                    'Firebase is not configured. Demo mode is enabled.',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: Colors.white70,
                    ),
                  ),
                ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF122912),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white10),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        snapshot.hasData
                            ? 'UV: ${data.uvIndex.toStringAsFixed(1)} | ${data.uvCategory}\n${data.cropAction}'
                            : 'Waiting for live Firebase data...',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                    if (isLoading)
                      const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.45,
                children: [
                  StatCard(
                    label: 'TEMPERATURE',
                    value: data.temperature.toStringAsFixed(1),
                    unit: '°C',
                    sub: data.tempStatus,
                    color: const Color(0xFFEF5350),
                    icon: Icons.thermostat_rounded,
                  ),
                  StatCard(
                    label: 'HUMIDITY',
                    value: data.humidity.toStringAsFixed(1),
                    unit: '%',
                    sub: data.humidStatus,
                    color: const Color(0xFF29B6F6),
                    icon: Icons.water_drop_rounded,
                  ),
                  StatCard(
                    label: 'UV INDEX',
                    value: data.uvIndex.toStringAsFixed(1),
                    unit: '',
                    sub: data.uvCategory,
                    color: Color(SensorData.uvColor(data.uvCategory)),
                    icon: Icons.wb_sunny_rounded,
                  ),
                  StatCard(
                    label: 'ALERTS',
                    value: data.alertCount.toString(),
                    unit: '',
                    sub: data.alertActive ? 'Active' : 'None',
                    color: data.alertActive
                        ? const Color(0xFFEF5350)
                        : const Color(0xFF43A047),
                    icon: Icons.warning_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F1E0F),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white10),
                ),
                child: Text(
                  snapshot.hasData
                      ? 'Recommended action: ${data.cropAction}'
                      : 'Live data is not yet available.',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: Colors.white70,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
