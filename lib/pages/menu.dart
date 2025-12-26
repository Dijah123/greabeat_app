import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'menu_detail.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  String searchQuery = "";

  final List<Map<String, dynamic>> manualFoods = [
    {
      "name": "Golden Dimsum",
      "price": 30000,
      "image": "assets/images/dimsum.png",
      "rating": 4.8,
      "desc": "Delicious dimsum filled with savory chicken and shrimp.",
      "distance": "2 km",
      "time": "15 min",
      "restaurantId": "resto1",
      "restaurantName": "Dimsum House",
      "isManual": true,
    },
    {
      "name": "Kebab",
      "price": 10000,
      "image": "assets/images/kebab.png",
      "rating": 4.9,
      "desc":
          "Tasty kebab with tender grilled beef wrapped in a soft tortilla.",
      "distance": "3 km",
      "time": "10 min",
      "restaurantId": "resto2",
      "restaurantName": "Kebab Corner",
      "isManual": true,
    },
    {
      "name": "Cheese Burger",
      "price": 50000,
      "image": "assets/images/cheseBurger.png",
      "rating": 4.7,
      "desc": "Juicy beef burger with melted cheese.",
      "distance": "1 km",
      "time": "15 min",
      "restaurantId": "resto3",
      "restaurantName": "Burger & Drinks",
      "isManual": true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff4C33E0),
      appBar: AppBar(
        title: const Text('Menu', style: TextStyle(color: Colors.black87)),
        backgroundColor: const Color(0xff4C33E0),
        centerTitle: true,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // SEARCH BAR
            TextField(
              decoration: InputDecoration(
                hintText: "Search menu...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value.toLowerCase();
                });
              },
            ),
            const SizedBox(height: 12),

            // GRIDVIEW MENU
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('menu')
                    .snapshots(),
                builder: (context, snapshot) {
                  List<Map<String, dynamic>> allFoods = [...manualFoods];

                  if (snapshot.hasError) {
                    return const Center(
                      child: Text(
                        "Gagal memuat data",
                        style: TextStyle(color: Colors.black54),
                      ),
                    );
                  }

                  if (!snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Colors.deepPurple,
                      ),
                    );
                  }

                  // Tambahkan menu dari Firestore
                  final docs = snapshot.data!.docs;
                  for (var doc in docs) {
                    final data = doc.data() as Map<String, dynamic>;
                    allFoods.add({
                      "name": data["name"] ?? "No Name",
                      "price": data["price"] ?? 0,
                      "image": data["imageUrl"] ?? "",
                      "rating": data["rating"] ?? 4.5,
                      "desc": data["description"] ?? "",
                      "distance": data["distance"] ?? "3 km",
                      "time": data["time"] ?? "30 min",
                      "restaurantId": data["restaurantId"] ?? "",
                      "restaurantName": data["restaurantName"] ?? "",
                      "isManual": false,
                    });
                  }

                  // FILTER BERDASARKAN SEARCH
                  if (searchQuery.isNotEmpty) {
                    allFoods = allFoods
                        .where(
                          (food) => food["name"]
                              .toString()
                              .toLowerCase()
                              .contains(searchQuery),
                        )
                        .toList();
                  }

                  return GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.72,
                        ),
                    itemCount: allFoods.length,
                    itemBuilder: (context, index) {
                      final food = allFoods[index];

                      ImageProvider imgProvider;
                      if (food["isManual"]) {
                        imgProvider = AssetImage(food["image"]);
                      } else if (food["image"] != "") {
                        imgProvider = NetworkImage(food["image"]);
                      } else {
                        imgProvider = const AssetImage(
                          "assets/images/default.png",
                        );
                      }

                      return GestureDetector(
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
                            color: Colors.deepPurpleAccent,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Stack(
                            children: [
                              Column(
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
                                  Text(
                                    food["name"],
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.black87,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Rp${food["price"]}",
                                    style: const TextStyle(
                                      color: Colors.deepOrange,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                ],
                              ),
                              Positioned(
                                right: 8,
                                bottom: 8,
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: IconButton(
                                    icon: const Icon(
                                      Icons.add,
                                      color: Colors.deepPurple,
                                    ),
                                    onPressed: () {},
                                  ),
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
      ),
    );
  }
}
