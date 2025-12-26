import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'payment.dart';

class CartPage extends StatefulWidget {
  final Map<String, dynamic>? addedItem;

  const CartPage({super.key, this.addedItem});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final String userId = FirebaseAuth.instance.currentUser!.uid;
  List<Map<String, dynamic>> cartItems = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchCart();
  }

  // ---------------- FETCH CART ----------------
  Future<void> fetchCart() async {
    setState(() => isLoading = true);

    final cartSnapshot = await FirebaseFirestore.instance
        .collection("users")
        .doc(userId)
        .collection("cart")
        .get();

    cartItems = cartSnapshot.docs.map((doc) {
      var data = Map<String, dynamic>.from(doc.data());
      data["id"] = doc.id;
      return data;
    }).toList();

    if (widget.addedItem != null) {
      await addItem(widget.addedItem!);
    }

    setState(() => isLoading = false);
  }

  // ---------------- ADD ITEM ----------------
  Future<void> addItem(Map<String, dynamic> item) async {
    final existing = cartItems.indexWhere((i) => i["name"] == item["name"]);
    if (existing != -1) {
      cartItems[existing]["qty"] = (cartItems[existing]["qty"] ?? 0) + 1;
      await FirebaseFirestore.instance
          .collection("users")
          .doc(userId)
          .collection("cart")
          .doc(cartItems[existing]["id"])
          .update({"qty": cartItems[existing]["qty"]});
    } else {
      Map<String, dynamic> newItem = {
        "name": item["name"],
        "price": item["price"] ?? 0,
        "qty": 1,
        "image": item["image"] ?? "",
      };

      final docRef = await FirebaseFirestore.instance
          .collection("users")
          .doc(userId)
          .collection("cart")
          .add(newItem);

      newItem["id"] = docRef.id;
      cartItems.add(newItem);
    }
    setState(() {});
  }

  // ---------------- QTY FUNCTIONS ----------------
  Future<void> increaseQty(int index) async {
    cartItems[index]["qty"] = (cartItems[index]["qty"] ?? 0) + 1;

    await FirebaseFirestore.instance
        .collection("users")
        .doc(userId)
        .collection("cart")
        .doc(cartItems[index]["id"])
        .update({"qty": cartItems[index]["qty"]});

    setState(() {});
  }

  Future<void> decreaseQty(int index) async {
    if ((cartItems[index]["qty"] ?? 0) > 1) {
      cartItems[index]["qty"] = (cartItems[index]["qty"] ?? 0) - 1;
      await FirebaseFirestore.instance
          .collection("users")
          .doc(userId)
          .collection("cart")
          .doc(cartItems[index]["id"])
          .update({"qty": cartItems[index]["qty"]});
    } else {
      await deleteItem(index);
    }
    setState(() {});
  }

  Future<void> deleteItem(int index) async {
    await FirebaseFirestore.instance
        .collection("users")
        .doc(userId)
        .collection("cart")
        .doc(cartItems[index]["id"])
        .delete();

    cartItems.removeAt(index);
    setState(() {});
  }

  // ---------------- TOTAL PRICE ----------------
  int get totalPrice {
    int total = 0;
    for (var item in cartItems) {
      final price = (item["price"] is int)
          ? item["price"] as int
          : int.tryParse('${item["price"]}') ?? 0;

      final qty = (item["qty"] is int)
          ? item["qty"] as int
          : int.tryParse('${item["qty"]}') ?? 0;

      total += price * qty;
    }
    return total;
  }

  // ---------------- BUY NOW ----------------
  void buyNow() {
    if (cartItems.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Keranjang masih kosong!")));
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentPage(
          totalPrice: totalPrice,
          cartItems: List<Map<String, dynamic>>.from(cartItems),
        ),
      ),
    ).then((paid) async {
      if (paid == true) {
        for (var item in cartItems) {
          await FirebaseFirestore.instance
              .collection("users")
              .doc(userId)
              .collection("cart")
              .doc(item["id"])
              .delete();
        }

        setState(() {
          cartItems.clear();
        });
      }
    });
  }

  // ---------------- IMAGE DETECTION ----------------
  ImageProvider getImage(String img) {
    if (img.startsWith("assets/")) {
      return AssetImage(img);
    } else if (img.startsWith("http")) {
      return NetworkImage(img);
    } else {
      return const AssetImage("assets/images/default.png");
    }
  }

  // ---------------- BUILD UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff4C33E0),
      appBar: AppBar(
        title: const Text("My Cart", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xff4C33E0),
        centerTitle: true,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Expanded(
                    child: cartItems.isEmpty
                        ? const Center(
                            child: Text(
                              "Keranjang masih kosong 😢",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 18,
                              ),
                            ),
                          )
                        : ListView.builder(
                            itemCount: cartItems.length,
                            itemBuilder: (context, index) {
                              final item = cartItems[index];
                              final String img = (item["image"] ?? "")
                                  .toString();

                              return Container(
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    radius: 28,
                                    backgroundImage: getImage(img),
                                    backgroundColor: Colors.transparent,
                                  ),
                                  title: Text(
                                    item["name"] ?? "-",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    "Rp${item["price"] ?? 0}",
                                    style: const TextStyle(
                                      color: Colors.redAccent,
                                    ),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.remove_circle,
                                          color: Colors.white,
                                        ),
                                        onPressed: () => decreaseQty(index),
                                      ),
                                      Text(
                                        "${item["qty"] ?? 0}",
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.add_circle,
                                          color: Colors.white,
                                        ),
                                        onPressed: () => increaseQty(index),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.redAccent,
                                        ),
                                        onPressed: () => deleteItem(index),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),

                  // ---------------- TOTAL & BUTTON ----------------
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Total",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                              ),
                            ),
                            Text(
                              "Rp$totalPrice",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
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
                          onPressed: buyNow,
                          child: const Text(
                            "Buy Now",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
