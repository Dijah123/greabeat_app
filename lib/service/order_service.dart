import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==============================
  // CREATE ORDER (CUSTOMER)
  // ==============================
  Future<String> createOrder({
    required List<Map<String, dynamic>> items,
    required int total,
    required int discount,
    required int finalTotal,
    required String address,
    required String method,
    required String? walletMethod,
    required String walletNumber,
    required String voucherCode,
  }) async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) throw "User belum login!";

    DocumentReference docRef = await _firestore.collection("orders").add({
      "userId": user.uid,
      "items": items,
      "total": total,
      "discount": discount,
      "final_total": finalTotal,
      "voucher": voucherCode,
      "address": address,
      "method": method,
      "walletMethod": walletMethod,
      "walletNumber": walletNumber,

      // Status awal
      "status": "order_received",

      // Driver belum ada
      "driver_id": null,
      "driver_name": null,
      "driver_location": null,

      "timestamp": FieldValue.serverTimestamp(),
    });

    await docRef.update({"order_id": docRef.id});

    return docRef.id;
  }

  // ==============================
  // DRIVER → ambil order
  // ==============================
  Future<void> setDriver(
    String orderId,
    String driverId,
    String driverName,
  ) async {
    await _firestore.collection("orders").doc(orderId).update({
      "driver_id": driverId,
      "driver_name": driverName,
    });
  }

  // ==============================
  // UPDATE STATUS
  // ==============================
  Future<void> updateStatus(String orderId, String newStatus) async {
    await _firestore.collection("orders").doc(orderId).update({
      "status": newStatus,
      "updatedAt": FieldValue.serverTimestamp(),
    });
  }

  // ==============================
  // UPDATE DRIVER LOCATION
  // ==============================
  Future<void> updateDriverLocation(
    String orderId, {
    required double lat,
    required double lng,
  }) async {
    await _firestore.collection("orders").doc(orderId).update({
      "driver_location": {"lat": lat, "lng": lng},
    });
  }

  // ==============================
  // USER → LIST ORDER
  // ==============================
  Stream<QuerySnapshot> streamUserOrders() {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) throw "User belum login!";
    return _firestore
        .collection("orders")
        .where("userId", isEqualTo: user.uid)
        .orderBy("timestamp", descending: true)
        .snapshots();
  }

  // ==============================
  // TRACK ONE ORDER
  // ==============================
  Stream<DocumentSnapshot<Map<String, dynamic>>> streamOrder(String orderId) {
    return _firestore.collection("orders").doc(orderId).snapshots();
  }
}
