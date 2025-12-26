import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:grabeat_app/service/order_service.dart';

class DriverPage extends StatefulWidget {
  final String orderId;

  const DriverPage({super.key, required this.orderId});

  @override
  State<DriverPage> createState() => _DriverPageState();
}

class _DriverPageState extends State<DriverPage> {
  Position? currentPosition;
  Timer? timer;
  bool permissionGranted = false;

  @override
  void initState() {
    super.initState();
    _checkPermissionAndStart();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  /// ===========================
  /// Cek permission dan start lokasi
  /// ===========================
  Future<void> _checkPermissionAndStart() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always) {
      setState(() => permissionGranted = true);
      _startLocationUpdates();
    } else {
      setState(() => permissionGranted = false);
      print("Permission lokasi ditolak");
    }
  }

  /// ===========================
  /// Update lokasi setiap 3 detik
  /// ===========================
  void _startLocationUpdates() {
    timer = Timer.periodic(const Duration(seconds: 3), (_) async {
      try {
        Position pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );

        setState(() {
          currentPosition = pos;
        });

        // Update ke Firestore
        await OrderService().updateDriverLocation(
          widget.orderId,
          lat: pos.latitude,
          lng: pos.longitude,
        );
      } catch (e) {
        print("Error getting location: $e");
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!permissionGranted) {
      return Scaffold(
        appBar: AppBar(title: const Text("Driver Mode")),
        body: const Center(
          child: Text(
            "Aplikasi membutuhkan izin lokasi untuk bekerja",
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Driver Mode")),
      body: Center(
        child: currentPosition == null
            ? const CircularProgressIndicator()
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.location_on, size: 80, color: Colors.red),
                  const SizedBox(height: 10),
                  const Text(
                    "Mengirim lokasi...",
                    style: TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Lat : ${currentPosition!.latitude}\nLng : ${currentPosition!.longitude}",
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
      ),
    );
  }
}
