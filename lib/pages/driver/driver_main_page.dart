import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'driver_orders_page.dart';
import 'driver_delivery.dart';
import 'driver_profile.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DriverMainPage extends StatefulWidget {
  const DriverMainPage({super.key});

  @override
  State<DriverMainPage> createState() => _DriverMainPageState();
}

class _DriverMainPageState extends State<DriverMainPage> {
  int _currentIndex = 0;
  String? currentOrderId;
  User? driver;
  StreamSubscription? _activeOrderSub;

  @override
  void initState() {
    super.initState();
    driver = FirebaseAuth.instance.currentUser;
    _listenActiveOrder();
  }

  void _listenActiveOrder() {
    if (driver == null) return;

    // Stream hanya order milik driver dengan status aktif
    _activeOrderSub = FirebaseFirestore.instance
        .collection('orders')
        .where('driver_id', isEqualTo: driver!.uid)
        .where(
          'status',
          whereIn: [
            "driver_accepted",
            "driver_to_restaurant",
            "driver_arrived",
            "order_picked_up",
            "on_the_way",
          ],
        )
        .snapshots()
        .listen((snapshot) {
          setState(() {
            currentOrderId = snapshot.docs.isNotEmpty
                ? snapshot.docs.first.id
                : null;
          });
        });
  }

  @override
  void dispose() {
    _activeOrderSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DriverOrdersPage(driverId: driver?.uid ?? ""),
      currentOrderId != null
          ? DriverDeliveryPage(orderId: currentOrderId!)
          : const Center(child: Text("Belum ada pesanan aktif")),
      if (driver != null)
        DriverProfilePage(driver: driver!)
      else
        const Center(child: Text("Driver belum login")),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xff4C33E0),
        unselectedItemColor: Colors.grey,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: "Orders"),
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_bike),
            label: "Tracking",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}
