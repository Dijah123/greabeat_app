import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PaymentPage extends StatefulWidget {
  final int totalPrice;
  final List<Map<String, dynamic>> cartItems;

  const PaymentPage({
    super.key,
    required this.totalPrice,
    required this.cartItems,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

enum PaymentMethod { cash, wallet, bank }

class _PaymentPageState extends State<PaymentPage> {
  PaymentMethod? _selectedMethod;
  String? selectedWallet;
  String? selectedBank;
  bool isProcessing = false;
  bool isPaid = false;
  int discount = 0;

  final TextEditingController walletNumberController = TextEditingController();
  final TextEditingController bankAccountController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController voucherController = TextEditingController();

  final List<String> wallets = ["OVO", "Dana", "GoPay"];
  final List<String> banks = ["BCA", "Mandiri", "BNI", "BRI"];

  int get finalPrice => widget.totalPrice - discount;

  /// APPLY VOUCHER
  Future<void> applyVoucher() async {
    String code = voucherController.text.trim();
    if (code.isEmpty) {
      Snackbar("Masukkan kode voucher!");
      return;
    }

    try {
      DocumentSnapshot snapshot = await FirebaseFirestore.instance
          .collection("vouchers")
          .doc(code)
          .get();

      if (!snapshot.exists) {
        Snackbar("Voucher tidak valid!");
        return;
      }

      int value = snapshot["discount"] ?? 0;

      setState(() {
        discount = value;
      });

      Snackbar("Voucher berhasil diterapkan - Rp$value");
    } catch (e) {
      Snackbar("Terjadi kesalahan: $e");
    }
  }

  /// PROSES PEMBAYARAN & SIMPAN ORDER
  Future<void> pay() async {
    if (_selectedMethod == null) {
      Snackbar("Pilih metode pembayaran!");
      return;
    }

    if (_selectedMethod == PaymentMethod.wallet &&
        (selectedWallet == null || walletNumberController.text.isEmpty)) {
      Snackbar("Pilih e-wallet & isi nomor!");
      return;
    }

    if (_selectedMethod == PaymentMethod.bank &&
        (selectedBank == null || bankAccountController.text.isEmpty)) {
      Snackbar("Pilih bank & isi nomor rekening!");
      return;
    }

    if (addressController.text.isEmpty) {
      Snackbar("Isi alamat pengiriman!");
      return;
    }

    setState(() {
      isProcessing = true;
    });

    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null) throw "User belum login!";

      await FirebaseFirestore.instance.collection("orders").add({
        "userId": user.uid,
        "items": widget.cartItems,
        "total": widget.totalPrice,
        "discount": discount,
        "final_total": finalPrice,
        "address": addressController.text,
        "voucher": voucherController.text.trim(),
        "method": _selectedMethod.toString().split('.').last,
        "walletMethod": _selectedMethod == PaymentMethod.wallet
            ? selectedWallet
            : null,
        "walletNumber": _selectedMethod == PaymentMethod.wallet
            ? walletNumberController.text
            : null,
        "bankName": _selectedMethod == PaymentMethod.bank ? selectedBank : null,
        "bankAccount": _selectedMethod == PaymentMethod.bank
            ? bankAccountController.text
            : null,
        "status": "order_received",
        "timestamp": FieldValue.serverTimestamp(),
      });

      setState(() {
        isPaid = true;
      });

      await Future.delayed(const Duration(milliseconds: 500));

      // ======= STRUK DIALOG =======
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon centang
                  Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.green,
                    ),
                    padding: const EdgeInsets.all(16),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 48,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Pembayaran Berhasil",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // STRUK DIGITAL
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Struk Pembayaran",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const Divider(),

                        // Daftar item
                        ...widget.cartItems.map((item) {
                          int qty = item["qty"] ?? 1;
                          int price = item["price"] ?? 0;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(child: Text("${item['name']} x$qty")),
                                Text("Rp${qty * price}"),
                              ],
                            ),
                          );
                        }).toList(),

                        const Divider(),

                        // Subtotal
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Subtotal",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text("Rp${widget.totalPrice}"),
                          ],
                        ),

                        // Diskon
                        if (discount > 0)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Diskon",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                "- Rp$discount",
                                style: const TextStyle(color: Colors.green),
                              ),
                            ],
                          ),

                        const Divider(),

                        // Total Bayar
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Total Bayar",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              "Rp$finalPrice",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        // Metode Pembayaran
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Metode Pembayaran",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              _selectedMethod == PaymentMethod.wallet
                                  ? "$selectedWallet"
                                  : _selectedMethod == PaymentMethod.bank
                                  ? "$selectedBank"
                                  : "Cash",
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Tombol
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff4C33E0),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          "/order-history",
                          (route) => route.isFirst,
                        );
                      },
                      child: const Text(
                        "Lihat Status Pesanan",
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    } catch (e) {
      Snackbar("Error: $e");
    } finally {
      setState(() {
        isProcessing = false;
      });
    }
  }

  void Snackbar(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  InputDecoration input(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  Widget buildPaymentOption(PaymentMethod method, String label, IconData icon) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: _selectedMethod == method
          ? const Color(0xff4C33E0).withOpacity(0.2)
          : Colors.white,
      child: ListTile(
        leading: Icon(icon, color: const Color(0xff4C33E0)),
        title: Text(label),
        trailing: Radio<PaymentMethod>(
          value: method,
          groupValue: _selectedMethod,
          onChanged: (value) => setState(() => _selectedMethod = value),
        ),
        onTap: () => setState(() => _selectedMethod = method),
      ),
    );
  }

  Widget walletOption(String name) {
    return RadioListTile(
      value: name,
      groupValue: selectedWallet,
      title: Text(name),
      onChanged: (value) => setState(() => selectedWallet = value),
    );
  }

  Widget bankOption() {
    return DropdownButtonFormField<String>(
      value: selectedBank,
      hint: const Text("Pilih Bank"),
      items: banks
          .map((b) => DropdownMenuItem(value: b, child: Text(b)))
          .toList(),
      onChanged: (value) => setState(() => selectedBank = value),
      decoration: InputDecoration(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Widget buildCartSummary() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "Ringkasan Pesanan",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const Divider(),
            ...widget.cartItems.map((item) {
              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: AssetImage(item["image"]),
                ),
                title: Text(item["name"]),
                trailing: Text("${item["qty"]} x Rp${item["price"]}"),
              );
            }),
            const Divider(),
            infoRow("Total", "Rp${widget.totalPrice}"),
            if (discount > 0)
              infoRow("Diskon", "- Rp$discount", color: Colors.green),
            infoRow("Total Bayar", "Rp$finalPrice"),
          ],
        ),
      ),
    );
  }

  Widget infoRow(String label, String value, {Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(
          value,
          style: TextStyle(fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }

  Widget buttonBayar() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder: (child, animation) {
        return ScaleTransition(scale: animation, child: child);
      },
      child: isProcessing
          ? SizedBox(
              key: const ValueKey("loading"),
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff4C33E0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                ),
              ),
            )
          : isPaid
          ? SizedBox(
              key: const ValueKey("paid"),
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 28),
              ),
            )
          : SizedBox(
              key: const ValueKey("payButton"),
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: pay,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff4C33E0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text(
                  "Bayar Sekarang",
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Metode Pembayaran"),
        backgroundColor: const Color(0xff4C33E0),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildCartSummary(),
            const SizedBox(height: 16),
            const Text(
              "Alamat Pengiriman",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            TextField(
              controller: addressController,
              maxLines: 2,
              decoration: input("Masukkan alamat lengkap"),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: voucherController,
              decoration: input("Masukkan kode voucher").copyWith(
                suffixIcon: TextButton(
                  onPressed: applyVoucher,
                  child: const Text("Terapkan"),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "Pilih Metode Pembayaran",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            buildPaymentOption(PaymentMethod.cash, "Cash / COD", Icons.money),
            buildPaymentOption(
              PaymentMethod.wallet,
              "Dompet Digital",
              Icons.wallet,
            ),
            buildPaymentOption(
              PaymentMethod.bank,
              "Bank Transfer",
              Icons.account_balance,
            ),
            if (_selectedMethod == PaymentMethod.wallet) ...[
              const SizedBox(height: 10),
              const Text(
                "Pilih Dompet Digital",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              ...wallets.map(walletOption).toList(),
              TextField(
                controller: walletNumberController,
                decoration: input("Masukkan nomor e-wallet"),
                keyboardType: TextInputType.phone,
              ),
            ],
            if (_selectedMethod == PaymentMethod.bank) ...[
              const SizedBox(height: 10),
              const Text(
                "Bank Transfer",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              bankOption(),
              const SizedBox(height: 10),
              TextField(
                controller: bankAccountController,
                decoration: input("Nomor Rekening"),
                keyboardType: TextInputType.number,
              ),
            ],
            const SizedBox(height: 25),
            buttonBayar(),
          ],
        ),
      ),
    );
  }
}
