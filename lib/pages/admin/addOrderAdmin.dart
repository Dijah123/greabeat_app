// addOrderAdmin.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddOrderAdminPage extends StatefulWidget {
  final String? orderId;
  const AddOrderAdminPage({super.key, this.orderId});

  @override
  State<AddOrderAdminPage> createState() => _AddOrderAdminPageState();
}

class _AddOrderAdminPageState extends State<AddOrderAdminPage> {
  String customerName = '';
  String customerUid = '';
  List<Map<String, dynamic>> cart = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.orderId != null) _loadOrder();
  }

  Future<void> _loadOrder() async {
    setState(() => _loading = true);
    final doc = await FirebaseFirestore.instance
        .collection('orders')
        .doc(widget.orderId)
        .get();
    if (doc.exists) {
      final d = doc.data()!;
      customerName = (d['customer_name'] ?? '').toString();
      customerUid = (d['userId'] ?? '').toString();
      final items = (d['items'] as List<dynamic>?) ?? [];
      cart = items.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    setState(() => _loading = false);
  }

  void _addMenu(Map<String, dynamic> menu) {
    final idx = cart.indexWhere((c) => c['id'] == menu['id']);
    if (idx >= 0) {
      cart[idx]['qty'] = (cart[idx]['qty'] ?? 0) + 1;
    } else {
      cart.add({
        'id': menu['id'],
        'name': menu['name'],
        'price': menu['price'],
        'qty': 1,
        'image': menu['imageUrl'] ?? '',
      });
    }
    setState(() {});
  }

  void _inc(int i) {
    cart[i]['qty'] = (cart[i]['qty'] ?? 0) + 1;
    setState(() {});
  }

  void _dec(int i) {
    if ((cart[i]['qty'] ?? 0) > 1) {
      cart[i]['qty'] = cart[i]['qty'] - 1;
    } else {
      cart.removeAt(i);
    }
    setState(() {});
  }

  /// Safe total calculation — handles int/double/string/null
  int get total {
    return cart.fold<int>(0, (int sum, item) {
      // parse price safely (supports int, double, or string numbers)
      final priceNum = num.tryParse(item['price']?.toString() ?? '') ?? 0;
      final qtyNum = num.tryParse(item['qty']?.toString() ?? '') ?? 0;

      final double price = priceNum.toDouble();
      final double qty = qtyNum.toDouble();

      // compute subtotal as double then convert to int (rounded)
      final int subtotal = (price * qty).round();

      return sum + subtotal;
    });
  }

  Future<void> _save() async {
    if (cart.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Add at least one item')));
      return;
    }
    setState(() => _loading = true);
    final payload = {
      'customer_name': customerName,
      'userId': customerUid.isNotEmpty ? customerUid : 'admin-order',
      'items': cart,
      'total': total,
      'final_total': total,
      'status': 'order_received',
      'timestamp': FieldValue.serverTimestamp(),
    };
    try {
      if (widget.orderId == null) {
        await FirebaseFirestore.instance.collection('orders').add(payload);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Order created')));
      } else {
        await FirebaseFirestore.instance
            .collection('orders')
            .doc(widget.orderId)
            .update(payload);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Order updated')));
      }
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Widget _menuList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('menu')
          .orderBy('name')
          .snapshots(),
      builder: (context, snap) {
        if (!snap.hasData)
          return const Center(child: CircularProgressIndicator());
        final docs = snap.data!.docs;
        if (docs.isEmpty) return const Center(child: Text('No menu'));
        return SizedBox(
          height: 150,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final d = docs[i];
              final m = d.data() as Map<String, dynamic>;
              return GestureDetector(
                onTap: () => _addMenu({
                  'id': d.id,
                  'name': m['name'],
                  'price': m['price'],
                  'imageUrl': m['imageUrl'],
                }),
                child: Container(
                  width: 140,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  child: Card(
                    child: Column(
                      children: [
                        Expanded(
                          child: (m['imageUrl'] ?? '').toString().isNotEmpty
                              ? Image.network(
                                  m['imageUrl'],
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                )
                              : Image.asset(
                                  'assets/images/default_food.png',
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(6),
                          child: Column(
                            children: [
                              Text(m['name'] ?? '-'),
                              Text('Rp ${m['price'] ?? 0}'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.orderId == null ? 'Add Order' : 'Edit Order'),
        backgroundColor: const Color(0xff4C33E0),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Customer name (optional)',
                    ),
                    onChanged: (v) => customerName = v,
                  ),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Customer UID (optional)',
                    ),
                    onChanged: (v) => customerUid = v,
                  ),
                  const SizedBox(height: 12),
                  const Text('Choose menu (tap to add)'),
                  const SizedBox(height: 8),
                  _menuList(),
                  const SizedBox(height: 12),
                  Expanded(
                    child: cart.isEmpty
                        ? const Center(child: Text('Cart is empty'))
                        : ListView.builder(
                            itemCount: cart.length,
                            itemBuilder: (context, i) {
                              final it = cart[i];
                              return Card(
                                child: ListTile(
                                  title: Text(it['name'] ?? '-'),
                                  subtitle: Text('Rp ${it['price']}'),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.remove),
                                        onPressed: () => _dec(i),
                                      ),
                                      Text('${it['qty']}'),
                                      IconButton(
                                        icon: const Icon(Icons.add),
                                        onPressed: () => _inc(i),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [const Text('Total'), Text('Rp $total')],
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: _save,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff4C33E0),
                            minimumSize: const Size.fromHeight(45),
                          ),
                          child: const Text('Create Order'),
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
