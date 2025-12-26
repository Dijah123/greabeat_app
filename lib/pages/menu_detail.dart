import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'restaurant_detail_page.dart';
import 'cart.dart';

class MenuDetailPage extends StatelessWidget {
  final Map<String, dynamic> food;

  const MenuDetailPage({super.key, required this.food});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff4C33E0),
      appBar: AppBar(
        backgroundColor: const Color(0xff4C33E0),
        elevation: 0,
        title: Text(food["name"], style: const TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ✅ Gambar otomatis asset / URL
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: food["isManual"] == true
                    ? Image.asset(food["image"], height: 180, fit: BoxFit.cover)
                    : Image.network(
                        food["image"],
                        height: 180,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          height: 180,
                          color: Colors.grey,
                          child: const Center(child: Icon(Icons.broken_image)),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 20),

            Text(
              food["name"],
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            Text(
              "⭐ ${food["rating"]}   📍 ${food["distance"]}   ⏱ ${food["time"]}",
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 15),

            Text(
              "Rp${food["price"]}",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 15),

            Text(
              food["desc"],
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 25),

            // ✅ Tombol Lihat Toko
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white24,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 100,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RestaurantDetailPage(
                      restaurantId: food["restaurantId"],
                      restaurantName: food["restaurantName"],
                    ),
                  ),
                );
              },
              child: const Text(
                "Lihat Toko",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 15),

            // ✅ Tombol Add to Cart
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xff4C33E0),
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 100,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              onPressed: () async {
                try {
                  final user = FirebaseAuth.instance.currentUser;
                  if (user == null) throw "User belum login!";

                  final cartRef = FirebaseFirestore.instance
                      .collection("users")
                      .doc(user.uid)
                      .collection("cart");

                  final query = await cartRef
                      .where("name", isEqualTo: food["name"])
                      .get();

                  if (query.docs.isNotEmpty) {
                    final docId = query.docs.first.id;
                    final currentQty = query.docs.first["qty"];
                    await cartRef.doc(docId).update({"qty": currentQty + 1});
                  } else {
                    await cartRef.add({
                      "name": food["name"],
                      "price": food["price"],
                      "image": food["image"],
                      "qty": 1,
                    });
                  }

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("${food["name"]} berhasil ditambahkan!"),
                      backgroundColor: Colors.green,
                    ),
                  );

                  // Bisa langsung buka CartPage atau tidak
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CartPage()),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Gagal: $e"),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: const Text(
                "Add to Cart",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
