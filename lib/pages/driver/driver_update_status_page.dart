// driver_update_status_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DriverUpdateStatusPage extends StatelessWidget {
  final String orderId;
  final String driverId;

  const DriverUpdateStatusPage({
    super.key,
    required this.orderId,
    required this.driverId,
  });

  // Langkah status pengiriman
  final List<Map<String, dynamic>> orderSteps = const [
    {
      "code": "driver_accepted",
      "label": "Driver Menerima Pesanan",
      "icon": Icons.assignment_turned_in,
      "color": Colors.blue,
    },
    {
      "code": "driver_to_restaurant",
      "label": "Menuju Restoran",
      "icon": Icons.directions_bike,
      "color": Colors.orange,
    },
    {
      "code": "driver_arrived",
      "label": "Driver Tiba di Restoran",
      "icon": Icons.location_on,
      "color": Colors.red,
    },
    {
      "code": "order_picked_up",
      "label": "Pesanan Diambil",
      "icon": Icons.shopping_bag,
      "color": Colors.purple,
    },
    {
      "code": "on_the_way",
      "label": "Dalam Perjalanan",
      "icon": Icons.delivery_dining,
      "color": Colors.teal,
    },
    {
      "code": "delivered",
      "label": "Pesanan Selesai",
      "icon": Icons.check_circle,
      "color": Colors.green,
    },
  ];

  // Warna untuk status
  Color _statusColor(String status) {
    final step = orderSteps.firstWhere(
      (s) => s["code"] == status,
      orElse: () => {"color": Colors.grey},
    );
    return step["color"];
  }

  // Update status di Firestore
  Future<void> updateStatus(BuildContext context, String newStatus) async {
    try {
      await FirebaseFirestore.instance
          .collection("orders")
          .doc(orderId)
          .update({
            "status": newStatus,
            "updatedAt": FieldValue.serverTimestamp(),
            "driver_id": driverId,
          });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Status berhasil diperbarui!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal update status: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Update Status Pesanan"),
        backgroundColor: const Color(0xff4C33E0),
      ),

      // Realtime listener document
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("orders")
            .doc(orderId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Pesanan tidak ditemukan"));
          }

          final order = snapshot.data!.data() as Map<String, dynamic>;
          final currentStatus = order["status"] as String? ?? "driver_accepted";

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: orderSteps.length,
            itemBuilder: (context, index) {
              final step = orderSteps[index];
              final bool isCurrent = currentStatus == step["code"];

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: step["color"].withOpacity(0.2),
                    child: Icon(step["icon"], color: step["color"]),
                  ),
                  title: Text(
                    step["label"],
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(step["code"]),
                  trailing: isCurrent
                      ? const Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 28,
                        )
                      : const Icon(Icons.radio_button_unchecked),
                  onTap: isCurrent || _canUpdate(currentStatus, step["code"])
                      ? () => updateStatus(context, step["code"])
                      : null,
                ),
              );
            },
          );
        },
      ),
    );
  }

  // Logika: driver hanya bisa update ke step berikutnya
  bool _canUpdate(String currentStatus, String nextStatus) {
    final currentIndex = orderSteps.indexWhere(
      (step) => step["code"] == currentStatus,
    );
    final nextIndex = orderSteps.indexWhere(
      (step) => step["code"] == nextStatus,
    );
    return nextIndex == currentIndex + 1;
  }
}
