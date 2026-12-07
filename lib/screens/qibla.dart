import 'package:quran_app/l10n/app_localizations.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quran_app/ad_manager/controller_ads.dart';
import 'package:geolocator/geolocator.dart';

import '../providers/jafari_prayer_time_controller.dart';
import '../providers/qibala.dart';
import '../rescoures/appcolor.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  double _lastTurns = 0;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<QiblaProvider>(context, listen: false);
    provider.initQibla();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<QiblaProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return Scaffold(
            backgroundColor: Appcolor.bg,
            appBar: AppBar(
              title: Text(AppLocalizations.of(context).qiblaCompass, style: TextStyle(fontSize: 20)),
              backgroundColor: Appcolor.appbarbg,
              leading: IconButton(
                icon: Icon(Icons.arrow_back, size: 24),
                onPressed: () {
                  Provider.of<InterAdController>(context, listen: false).onTapped();
                  Navigator.pop(context);
                },
              ),
            ),
            body: Center(
              child: CircularProgressIndicator(color: Colors.green, strokeWidth: 3),
            ),
          );
        }

        if (provider.error != null) {
          return Scaffold(
            backgroundColor: Appcolor.bg,
            appBar: AppBar(
              title: Text(AppLocalizations.of(context).qiblaCompass, style: TextStyle(fontSize: 20)),
              backgroundColor: Appcolor.appbarbg,
              leading: IconButton(
                icon: Icon(Icons.arrow_back, size: 24),
                onPressed: () {
                  Provider.of<InterAdController>(context, listen: false).onTapped();
                  Navigator.pop(context);
                },
              ),
            ),
            body: Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.location_off, size: 60, color: Colors.red),
                    SizedBox(height: 16),
                    Text(
                      provider.errorType == 'location_disabled'
                          ? AppLocalizations.of(context).locationServicesDisabledTitle
                          : provider.errorType == 'permission_denied'
                              ? AppLocalizations.of(context).locationPermissionDeniedTitle
                              : AppLocalizations.of(context).connectionError,
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 10),
                    Text(
                      provider.error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    SizedBox(height: 30),
                    ElevatedButton.icon(
                      onPressed: () => provider.retry(),
                      icon: Icon(Icons.refresh, size: 20),
                      label: Text(AppLocalizations.of(context).retry),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        textStyle: TextStyle(fontSize: 14),
                      ),
                    ),
                    if (provider.errorType == 'location_disabled' || provider.errorType == 'permission_denied') ...[
                      SizedBox(height: 12),
                      TextButton.icon(
                        onPressed: () async {
                          if (provider.errorType == 'location_disabled') {
                            await Geolocator.openLocationSettings();
                          } else {
                            await Geolocator.openAppSettings();
                          }
                        },
                        icon: Icon(Icons.settings, size: 18),
                        label: Text(provider.errorType == 'location_disabled' ? AppLocalizations.of(context).openLocationSettings : AppLocalizations.of(context).openAppSettings),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.green,
                          textStyle: TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }

        double qibla = provider.qiblaData?.qiblaDirection ?? 0;
        double heading = provider.qiblaData?.heading ?? 0;

        // Angle in turns (0.0 to 1.0) for AnimatedRotation
        double targetTurns = (qibla - heading) / 360;
        
        // Find shortest path to avoid full 360 spin jumps
        double diff = targetTurns - _lastTurns;
        diff = diff - diff.round(); // Normalizes to [-0.5, 0.5]
        _lastTurns += diff;

        return Scaffold(
          backgroundColor: Appcolor.bg,
          appBar: AppBar(
            title: Text(AppLocalizations.of(context).qiblaCompass, style: TextStyle(fontSize: 20)),
            backgroundColor: Appcolor.appbarbg,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, size: 24),
              onPressed: () {
                Provider.of<InterAdController>(context, listen: false).onTapped();
                Navigator.pop(context);
              },
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.my_location, size: 22),
                onPressed: () {
                   Provider.of<PrayerTimesProvider>(context, listen: false).initialize();
                },
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: Center(
                  child: AnimatedRotation(
                    turns: _lastTurns,
                    duration: const Duration(milliseconds: 300),
                    child: Image.asset(
                      "assets/images/qibla.webp",
                      width: 320,
                      height: 320,
                      errorBuilder: (_, __, ___) => Container(
                        width: 280,
                        height: 280,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.green, width: 4),
                        ),
                        child: Center(
                          child: Text(
                            AppLocalizations.of(context).compassImageMissing,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Info panel
              Container(
                width: 380,
                height: 120,
                margin: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Appcolor.appbarbg.withAlpha(200),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildInfoItem(AppLocalizations.of(context).qibla, qibla, isQibla: true),
                        _buildInfoItem(AppLocalizations.of(context).heading, heading),
                      ],
                    ),
                    Divider(height: 24, color: Colors.grey),
                    Text('🕋 Face the Qibla direction', style: TextStyle(color: Colors.green, fontSize: 13)),
                  ],
                ),
              ),
              SizedBox(height: 40)
            ],
          ),
        );
      },
    );
  }

// Helper for info items
  Widget _buildInfoItem(String label, double value, {bool isQibla = false}) {
    return Column(
      children: [
        Icon(isQibla ? Icons.north : Icons.explore, color: Colors.green, size: 20),
        SizedBox(height: 2),
        Text(label, style: TextStyle(color: Colors.black87, fontSize: 12)),
        SizedBox(height: 2),
        Text('${value.toStringAsFixed(1)}°',
            style: TextStyle(color: Colors.green, fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }
}