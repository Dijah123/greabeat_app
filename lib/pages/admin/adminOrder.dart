import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'addOrderAdmin.dart';
import 'package:intl/intl.dart';

class OrdersAdminPage extends StatelessWidget {
  const OrdersAdminPage({super.key});

  String _fmt(Timestamp? t) {
    if (t == null) return '-';
    return DateFormat('dd MMM yyyy - HH:mm').format(t.toDate());
  }

  // STATUS BARU
  final List<String> statuses = const [
    "order_received",
    "preparing",
    "ready",
    "on_the_way",
    "delivered",
  ];

  void _updateStatus(String id, String status) {
    FirebaseFirestore.instance.collection('orders').doc(id).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  bool isValidUrl(String url) {
    return url.startsWith('http://') || url.startsWith('https://');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppBar(
          title: const Text('Orders'),
          backgroundColor: const Color(0xff4C33E0),
          automaticallyImplyLeading: false,
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('orders')
                .orderBy('timestamp', descending: true)
                .snapshots(),
            builder: (context, snap) {
              if (snap.hasError) {
                return Center(child: Text('Error: ${snap.error}'));
              }
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs = snap.data!.docs;
              if (docs.isEmpty) {
                return const Center(child: Text('No orders yet.'));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: docs.length,
                itemBuilder: (context, i) {
                  final d = docs[i];
                  final data = d.data() as Map<String, dynamic>;
                  final items = (data['items'] ?? []) as List;

                  // Ambil gambar pertama dari item
                  String? imageUrl = items.isNotEmpty
                      ? items[0]['image']
                      : null;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: CircleAvatar(
                        radius: 25,
                        backgroundImage: imageUrl != null
                            ? (isValidUrl(imageUrl)
                                  ? NetworkImage(imageUrl)
                                  : AssetImage(imageUrl) as ImageProvider)
                            : null,
                        child: imageUrl == null
                            ? const Icon(Icons.fastfood)
                            : null,
                      ),
                      title: Text(items.isNotEmpty ? items[0]['name'] : '-'),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Total: Rp ${data['final_total'] ?? 0}'),
                          Text('Time: ${_fmt(data['timestamp'])}'),
                        ],
                      ),
                      trailing: DropdownButton<String>(
                        value: statuses.contains(data['status'])
                            ? data['status']
                            : null,
                        hint: const Text("Select"),
                        items: statuses
                            .map(
                              (s) => DropdownMenuItem(
                                value: s,
                                child: Text(s.replaceAll("_", " ")),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => _updateStatus(d.id, v!),
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddOrderAdminPage(orderId: d.id),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: FloatingActionButton(
            backgroundColor: const Color(0xff4C33E0),
            child: const Icon(Icons.add),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddOrderAdminPage()),
            ),
          ),
        ),
      ],
    );
  }
}
