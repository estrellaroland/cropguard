// lib/screens/alerts_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cropguard/models/sensor_data.dart';
import 'package:cropguard/services/firebase_service.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<SensorData>>(
      stream: FirebaseService.liveHistory(),
      builder: (context, snapshot) {
        final alerts =
            (snapshot.data ?? []).where((d) => d.alertActive).toList();

        if (alerts.isEmpty) {
          return Center(
            child: Text(
              snapshot.hasData
                  ? 'No alerts detected.'
                  : 'Loading alert history...',
              style: GoogleFonts.inter(fontSize: 14, color: Colors.white54),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: alerts.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final item = alerts[index];
            final color = Color(SensorData.uvColor(item.uvCategory));
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color.withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Alert #${index + 1}',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'UV ${item.uvIndex.toStringAsFixed(1)} · ${item.uvCategory}',
                    style:
                        GoogleFonts.inter(fontSize: 13, color: Colors.white70),
                  ),
                  const SizedBox(height: 6),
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
