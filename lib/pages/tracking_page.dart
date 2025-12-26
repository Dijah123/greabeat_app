import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_status.dart';
import '../widgets/tracking_stepper.dart';

class TrackingPage extends StatelessWidget {
  final String orderId;

  const TrackingPage({Key? key, required this.orderId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final orderStream = FirebaseFirestore.instance
        .collection('orders')
        .doc(orderId)
        .snapshots();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Tracking Pesanan"),
        backgroundColor: const Color(0xff4C33E0),
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: orderStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final doc = snapshot.data;
          if (doc == null || !doc.exists) {
            return const Center(child: Text("Order tidak ditemukan."));
          }

          final data = doc.data()!;
          final statusStr = data["status"] ?? "order_received";
          final OrderStatus status = statusFromString(statusStr);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ============================
                // INFO PESANAN
                // ============================
                Card(
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          statusReadable(status),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text("Total: Rp ${data['final_total'] ?? 0}"),
                        Text(
                          "Waktu: ${data['timestamp'] != null ? DateTime.fromMillisecondsSinceEpoch((data['timestamp'] as Timestamp).millisecondsSinceEpoch).toLocal() : '-'}",
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                // ============================
                // STEP TRACKING
                // ============================
                TrackingStepper(status: status.name),
              ],
            ),
          );
        },
      ),
    );
  }
}
