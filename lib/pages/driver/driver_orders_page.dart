import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'driver_update_status_page.dart';
import 'package:grabeat_app/service/order_service.dart';

class DriverOrdersPage extends StatelessWidget {
  final String driverId;

  const DriverOrdersPage({super.key, required this.driverId});

  Color _statusColor(String status) {
    switch (status) {
      case "driver_searching":
        return Colors.grey;
      case "driver_accepted":
        return Colors.blue;
      case "driver_to_restaurant":
        return Colors.orange;
      case "driver_arrived":
        return Colors.red;
      case "order_picked_up":
        return Colors.purple;
      case "on_the_way":
        return Colors.teal;
      case "delivered":
        return Colors.green;
      case "cancelled":
        return Colors.redAccent;
      default:
        return Colors.grey;
    }
  }

  Future<void> _acceptOrder(String orderId) async {
    // Panggil OrderService sesuai signature terbaru
    await OrderService().setDriver(orderId, driverId, "Driver");
    await OrderService().updateStatus(orderId, "driver_accepted");
  }

  @override
  Widget build(BuildContext context) {
    if (driverId.isEmpty) {
      return const Center(child: Text("Driver belum login"));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Pesanan Driver"),
        backgroundColor: const Color(0xff4C33E0),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("orders")
            .where("driver_id", isEqualTo: driverId)
            .snapshots(), // Stream order milik driver
        builder: (context, driverSnapshot) {
          if (driverSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final driverOrders = driverSnapshot.data?.docs ?? [];

          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection("orders")
                .where("status", isEqualTo: "driver_searching")
                .snapshots(), // Order kosong
            builder: (context, availableSnapshot) {
              if (availableSnapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final availableOrders = availableSnapshot.data?.docs ?? [];

              if (driverOrders.isEmpty && availableOrders.isEmpty) {
                return const Center(
                  child: Text(
                    "Tidak ada pesanan tersedia",
                    style: TextStyle(fontSize: 18),
                  ),
                );
              }

              return ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  // Order aktif milik driver
                  ...driverOrders.map((order) {
                    final data = order.data() as Map<String, dynamic>;
                    final status = data["status"] ?? "unknown";
                    return _buildOrderCard(
                      context,
                      order.id,
                      data,
                      status,
                      active: true,
                    );
                  }).toList(),

                  // Order kosong
                  ...availableOrders.map((order) {
                    final data = order.data() as Map<String, dynamic>;
                    final status = data["status"] ?? "driver_searching";
                    return _buildOrderCard(
                      context,
                      order.id,
                      data,
                      status,
                      active: false,
                    );
                  }).toList(),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(
    BuildContext context,
    String orderId,
    Map<String, dynamic> data,
    String status, {
    required bool active,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: _statusColor(status).withOpacity(0.2),
            child: Icon(Icons.receipt_long, color: _statusColor(status)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Order #$orderId",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Status: $status",
                  style: TextStyle(
                    fontSize: 14,
                    color: _statusColor(status),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Total: Rp ${data['final_total'] ?? '-'}",
                  style: const TextStyle(fontSize: 14),
                ),
                Text(
                  "Alamat: ${data['address'] ?? '-'}",
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
          active
              ? IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DriverUpdateStatusPage(
                          orderId: orderId,
                          driverId: driverId,
                        ),
                      ),
                    );
                  },
                )
              : ElevatedButton(
                  onPressed: () async {
                    await _acceptOrder(orderId);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Pesanan berhasil diambil")),
                    );
                  },
                  child: const Text("Ambil Pesanan"),
                ),
        ],
      ),
    );
  }
}
