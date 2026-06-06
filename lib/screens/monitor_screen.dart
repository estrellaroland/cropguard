// lib/screens/monitor_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cropguard/models/sensor_data.dart';
import 'package:cropguard/services/firebase_service.dart';

class MonitorScreen extends StatelessWidget {
  const MonitorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<SensorData>>(
      stream: FirebaseService.liveHistory(),
      builder: (context, snapshot) {
        final history = snapshot.data ?? [];

        if (history.isEmpty) {
          return Center(
            child: Text(
              snapshot.hasData
                  ? 'No history available yet.'
                  : 'Loading UV history...',
              style: GoogleFonts.inter(fontSize: 14, color: Colors.white54),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: history.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final item = history[index];
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF122912),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'UV ${item.uvIndex.toStringAsFixed(1)} — ${item.uvCategory}',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Temp ${item.temperature.toStringAsFixed(1)}°C · Humidity ${item.humidity.toStringAsFixed(1)}%',
                    style:
                        GoogleFonts.inter(fontSize: 13, color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.cropAction,
                    style:
                        GoogleFonts.inter(fontSize: 12, color: Colors.white54),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
