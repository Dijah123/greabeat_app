import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'driver_update_status_page.dart';

class DriverOrderListPage extends StatelessWidget {
  final String driverId;

  const DriverOrderListPage({super.key, required this.driverId});

  Color _statusColor(String status) {
    switch (status) {
      case "pending":
        return Colors.orange;
      case "accepted":
      case "driver_accepted":
        return Colors.blue;
      case "on_delivery":
      case "on_the_way":
        return Colors.purple;
      case "completed":
      case "delivered":
        return Colors.green;
      case "canceled":
        return Colors.red;
      case "driver_searching":
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  Future<void> _takeOrder(String orderId) async {
    await FirebaseFirestore.instance.collection("orders").doc(orderId).update({
      "driver_id": driverId,
      "status": "driver_accepted",
      "updatedAt": FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pesanan Anda"),
        backgroundColor: const Color(0xff4C33E0),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection("orders").snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("Tidak ada pesanan.", style: TextStyle(fontSize: 18)),
            );
          }

          final allOrders = snapshot.data!.docs;

          // Order aktif driver
          final activeOrders = allOrders.where((doc) {
            final data = doc.data();
            return data['driver_id'] == driverId &&
                data['status'] != 'driver_searching';
          }).toList();

          // Order yang bisa diambil driver
          final availableOrders = allOrders.where((doc) {
            final data = doc.data();
            return data['driver_id'] == null &&
                data['status'] == 'driver_searching';
          }).toList();

          if (activeOrders.isEmpty && availableOrders.isEmpty) {
            return const Center(
              child: Text(
                "Tidak ada pesanan tersedia.",
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              if (activeOrders.isNotEmpty)
                ...activeOrders.map((order) {
                  final data = order.data();
                  final orderId = order.id;
                  final status = data['status'] ?? 'unknown';
                  return _buildOrderCard(
                    context,
                    orderId,
                    data,
                    status,
                    active: true,
                  );
                }).toList(),

              if (availableOrders.isNotEmpty)
                ...availableOrders.map((order) {
                  final data = order.data();
                  final orderId = order.id;
                  final status = data['status'] ?? 'driver_searching';
                  return _buildOrderCard(
                    context,
                    orderId,
                    data,
                    status,
                    active: false,
                  );
                }).toList(),
            ],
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
                    await _takeOrder(orderId);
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
