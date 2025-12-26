import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class OrderDetailPage extends StatelessWidget {
  final String orderId;

  const OrderDetailPage({Key? key, required this.orderId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Pesanan"),
        backgroundColor: const Color(0xff4C33E0),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: firestore.collection("orders").doc(orderId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Data pesanan tidak ditemukan"));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          String _toRupiah(num? value) {
            if (value == null) return "Rp 0";
            return NumberFormat.currency(
              locale: 'id_ID',
              symbol: 'Rp ',
              decimalDigits: 0,
            ).format(value);
          }

          String waktu = "Tidak tersedia";
          if (data["timestamp"] != null) {
            final date = (data["timestamp"] as Timestamp).toDate();
            waktu = DateFormat("dd MMM yyyy - HH:mm").format(date);
          }

          List items = data["items"] ?? [];
          num totalFix = data["final_total"] ?? data["total"] ?? 0;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: ListView(
              children: [
                _buildInfoTile("Status", data["status"] ?? "Unknown"),
                _buildInfoTile("Total Harga", _toRupiah(totalFix)),
                _buildInfoTile("Waktu Pemesanan", waktu),

                const SizedBox(height: 20),
                const Text(
                  "Daftar Pesanan:",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 10),

                if (items.isEmpty)
                  const Center(child: Text("Belum ada item pesanan"))
                else
                  ...items.map((item) {
                    int qty = item["qty"] ?? 0;
                    int price = item["price"] ?? 0;
                    int subtotal = qty * price;

                    return Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        title: Text(item["name"] ?? "-"),
                        subtitle: Text(
                          "Qty: $qty x ${_toRupiah(price)}",
                          style: const TextStyle(color: Colors.black54),
                        ),
                        trailing: Text(
                          _toRupiah(subtotal),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoTile(String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xff4C33E0).withOpacity(0.08),
        border: Border.all(color: const Color(0xff4C33E0)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Colors.black87,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: Color(0xff4C33E0),
            ),
          ),
        ],
      ),
    );
  }
}
