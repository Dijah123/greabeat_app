import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:grabeat_app/pages/tracking_page.dart';
import 'package:intl/intl.dart';
import 'orderDetail.dart';

class OrderHistoryPage extends StatefulWidget {
  const OrderHistoryPage({Key? key}) : super(key: key);

  @override
  _OrderHistoryPageState createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String selectedFilter = "semua";

  final List<Map<String, String>> trackingSteps = [
    {"key": "order_received", "label": "Order Diterima"},
    {"key": "preparing", "label": "Pesanan Sedang Dibuat"},
    {"key": "ready", "label": "Pesanan Selesai"},
    {"key": "on_the_way", "label": "Pesanan Diantar"},
    {"key": "delivered", "label": "Selesai"},
  ];

  String _formatDate(Timestamp time) {
    return DateFormat("dd MMM yyyy - HH:mm").format(time.toDate());
  }

  String _toRupiah(num value) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(value);
  }

  Color _statusColor(String status) {
    switch (status) {
      case "order_received":
        return Colors.blue;
      case "preparing":
        return Colors.orange;
      case "ready":
        return Colors.purple;
      case "on_the_way":
        return Colors.teal;
      case "delivered":
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  bool isValidUrl(String url) {
    if (url.isEmpty) return false;
    return url.startsWith("http://") || url.startsWith("https://");
  }

  Widget _trackingChip(String key, String label) {
    bool active = selectedFilter == key;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.symmetric(horizontal: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: active ? Colors.white : Colors.white24,
        borderRadius: BorderRadius.circular(20),
        border: active ? Border.all(color: Colors.white, width: 2) : null,
        boxShadow: active
            ? [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 6,
                  offset: Offset(0, 3),
                ),
              ]
            : [],
      ),
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedFilter = key;
          });
        },
        child: Text(
          label,
          style: TextStyle(
            color: active ? Color(0xff4C33E0) : Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String? userId = _auth.currentUser?.uid;

    return Scaffold(
      backgroundColor: const Color(0xffF3EFFF),
      appBar: AppBar(
        title: const Text("Riwayat Pesanan"),
        backgroundColor: const Color(0xff4C33E0),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Container(
            color: const Color(0xff4C33E0),
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _trackingChip("semua", "Semua"),
                  ...trackingSteps.map(
                    (s) => _trackingChip(s["key"]!, s["label"]!),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: userId == null
                ? const Center(child: Text("User tidak ditemukan"))
                : StreamBuilder<QuerySnapshot>(
                    stream: _firestore
                        .collection("orders")
                        .where("userId", isEqualTo: userId)
                        .orderBy("timestamp", descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError)
                        return Center(child: Text("Error: ${snapshot.error}"));
                      if (!snapshot.hasData)
                        return const Center(child: CircularProgressIndicator());

                      var orders = snapshot.data!.docs;

                      if (selectedFilter != "semua") {
                        orders = orders.where((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          return (data["status"] ?? "") == selectedFilter;
                        }).toList();
                      }

                      if (orders.isEmpty) {
                        return const Center(
                          child: Text(
                            "Tidak ada pesanan.",
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.all(10),
                        itemCount: orders.length,
                        itemBuilder: (context, index) {
                          var doc = orders[index];
                          var order = doc.data() as Map<String, dynamic>;

                          String status = order["status"] ?? "Unknown";
                          String waktu = order["timestamp"] != null
                              ? _formatDate(order["timestamp"])
                              : "-";
                          num total = order["final_total"] ?? 0;
                          List items = order["items"] ?? [];

                          String namaItem = items.isNotEmpty
                              ? items[0]["name"]
                              : "-";
                          String imageUrl = items.isNotEmpty
                              ? items[0]["image"]
                              : "";

                          // Handling gambar: fallback ke asset
                          Widget orderImage;
                          if (isValidUrl(imageUrl)) {
                            orderImage = Image.network(
                              imageUrl,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 60,
                                  height: 60,
                                  color: Colors.grey.shade300,
                                  child: const Icon(Icons.fastfood),
                                );
                              },
                            );
                          } else if (imageUrl.isNotEmpty) {
                            orderImage = Image.asset(
                              imageUrl,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                            );
                          } else {
                            orderImage = Container(
                              width: 60,
                              height: 60,
                              color: Colors.grey.shade300,
                              child: const Icon(Icons.fastfood),
                            );
                          }

                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      OrderDetailPage(orderId: doc.id),
                                ),
                              );
                            },
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 6,
                                    offset: Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: orderImage,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 6,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: _statusColor(
                                                  status,
                                                ).withOpacity(0.2),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                status,
                                                style: TextStyle(
                                                  color: _statusColor(status),
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                            Spacer(),
                                            TextButton.icon(
                                              onPressed: () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        TrackingPage(
                                                          orderId: doc.id,
                                                        ),
                                                  ),
                                                );
                                              },
                                              icon: const Icon(
                                                Icons.location_on,
                                                color: Color(0xff4C33E0),
                                                size: 18,
                                              ),
                                              label: const Text(
                                                "Tracking",
                                                style: TextStyle(
                                                  color: Color(0xff4C33E0),
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          namaItem,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          _toRupiah(total),
                                          style: const TextStyle(
                                            fontSize: 15,
                                            color: Colors.black87,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          waktu,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: Colors.black54,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
