import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DriverDeliveryPage extends StatefulWidget {
  final String orderId;
  const DriverDeliveryPage({super.key, required this.orderId});

  @override
  State<DriverDeliveryPage> createState() => _DriverDeliveryPageState();
}

class _DriverDeliveryPageState extends State<DriverDeliveryPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tracking Pengiriman"),
        backgroundColor: const Color(0xff4C33E0),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _firestore.collection("orders").doc(widget.orderId).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());

          final order = snapshot.data!.data() as Map<String, dynamic>? ?? {};
          final status = order["status"] ?? "Menunggu dijemput";

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 6),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Status Pengiriman:",
                        style: TextStyle(fontSize: 18),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        status,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                _buildButton("driver_to_restaurant"),
                _buildButton("order_picked_up"),
                _buildButton("on_the_way"),
                _buildButton("delivered"),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildButton(String newStatus) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 15),
      child: ElevatedButton(
        onPressed: () async {
          await _firestore.collection("orders").doc(widget.orderId).update({
            "status": newStatus,
            "updatedAt": FieldValue.serverTimestamp(),
          });
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xff4C33E0),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        child: Text(newStatus.replaceAll("_", " ").toUpperCase()),
      ),
    );
  }
}
