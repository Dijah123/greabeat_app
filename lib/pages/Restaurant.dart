import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'menu_detail.dart';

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
    return Scaffold(
      backgroundColor: const Color(0xff4C33E0),
      appBar: AppBar(
        title: Text(
          restaurantName,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xff4C33E0),
        centerTitle: true,
        elevation: 0,
      ),

      // ✅ Ambil daftar menu dari Firestore
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('restaurants')
            .doc(restaurantId)
            .collection('menus')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'Menu tidak tersedia 😢',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          final menus = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: menus.length,
            itemBuilder: (context, index) {
              final data = menus[index].data() as Map<String, dynamic>;

              /// ✅ Deteksi gambar otomatis (asset / url)
              ImageProvider menuImage;
              if ((data["image"] as String).startsWith("http")) {
                menuImage = NetworkImage(data["image"]);
              } else {
                menuImage = AssetImage("assets/images/${data["image"]}");
              }

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MenuDetailPage(
                        food: {
                          "id": menus[index].id,
                          "name": data["name"],
                          "price": data["price"],
                          "image": data["image"],
                          "rating": data["rating"],
                          "distance": data["distance"],
                          "time": data["time"],
                          "desc": data["desc"],
                        },
                      ),
                    ),
                  );
                },
                child: Card(
                  color: Colors.white.withOpacity(0.15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundImage: menuImage,
                      radius: 28,
                    ),
                    title: Text(
                      data["name"],
                      style: const TextStyle(
                        color: Colors.deepPurple,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      "Rp${data["price"]}",
                      style: const TextStyle(color: Colors.deepPurple),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
