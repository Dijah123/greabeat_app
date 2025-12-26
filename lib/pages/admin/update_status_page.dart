import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UpdateOrderStatusPage extends StatelessWidget {
  final String orderId;

  const UpdateOrderStatusPage({super.key, required this.orderId});

  final List<String> statuses = const [
    "order_received",
    "driver_searching",
    "driver_accepted",
    "driver_to_restaurant",
    "driver_arrived",
    "order_picked_up",
    "on_the_way",
    "delivered",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Update Order Status"),
        backgroundColor: Colors.deepPurple,
      ),
      body: ListView(
        children: statuses.map((s) {
          return ListTile(
            title: Text(s),
            trailing: ElevatedButton(
              onPressed: () async {
                await FirebaseFirestore.instance
                    .collection("orders")
                    .doc(orderId)
                    .update({"status": s});

                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text("Status diubah ke $s")));
              },
              child: const Text("Set"),
            ),
          );
        }).toList(),
      ),
    );
  }
}
