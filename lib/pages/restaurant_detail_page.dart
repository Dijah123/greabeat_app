// restaurant_detail_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'menu_detail.dart';
import 'restaurant_data.dart';
import 'cart.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RestaurantDetailPage extends StatelessWidget {
  final String restaurantId;
  final String restaurantName;

  const RestaurantDetailPage({
    super.key,
    required this.restaurantId,
    required this.restaurantName,
  });

  @override
  Widget build(BuildContext context) {
    final foods = manualFoods
        .where((f) => f["restaurantId"] == restaurantId)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          restaurantName,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xff4C33E0),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, // 2 kolom
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.8,
          ),
          itemCount: foods.length,
          itemBuilder: (context, index) {
            final food = foods[index];

            ImageProvider imgProvider = AssetImage(food["image"]);

            return Stack(
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MenuDetailPage(food: food),
                      ),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(
                        255,
                        71,
                        71,
                        206,
                      ).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(16),
                          ),
                          child: Image(
                            image: imgProvider,
                            height: 130,
                            width: double.infinity,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            food["name"],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.deepPurple,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Rp${food["price"]}",
                          style: const TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                ),
                // Tombol +1
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () async {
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
                          await cartRef.doc(docId).update({
                            "qty": currentQty + 1,
                          });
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
                            content: Text("${food["name"]} ditambahkan!"),
                            backgroundColor: Colors.green,
                          ),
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
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.add,
                        size: 20,
                        color: Color(0xff4C33E0),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
