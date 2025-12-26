import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'addMenu.dart';
import 'editMenu.dart';

class MenuAdminPage extends StatelessWidget {
  const MenuAdminPage({super.key});

  Future<void> _deleteMenu(BuildContext ctx, String id) async {
    final ok = await showDialog<bool>(
      context: ctx,
      builder: (c) => AlertDialog(
        title: const Text('Delete menu?'),
        content: const Text('Are you sure to delete this menu item?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (ok == true) {
      await FirebaseFirestore.instance.collection('menu').doc(id).delete();
      ScaffoldMessenger.of(
        ctx,
      ).showSnackBar(const SnackBar(content: Text('Menu deleted')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppBar(
          title: const Text('Menu Management'),
          backgroundColor: const Color(0xff4C33E0),
          automaticallyImplyLeading: false,
        ),

        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('menu')
                .orderBy('name')
                .snapshots(),
            builder: (context, snap) {
              if (snap.hasError)
                return Center(child: Text('Error: ${snap.error}'));
              if (!snap.hasData)
                return const Center(child: CircularProgressIndicator());

              final docs = snap.data!.docs;
              if (docs.isEmpty)
                return const Center(child: Text('No menu items yet.'));

              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: docs.length,
                itemBuilder: (context, i) {
                  final d = docs[i];
                  final data = d.data() as Map<String, dynamic>;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        radius: 28,
                        backgroundImage:
                            (data['imageUrl'] ?? '').toString().isNotEmpty
                            ? NetworkImage(data['imageUrl'])
                            : const AssetImage('assets/images/default_food.png')
                                  as ImageProvider,
                      ),
                      title: Text(
                        data['name'] ?? '-',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text("Rp ${data['price']}"),
                      trailing: PopupMenuButton(
                        onSelected: (v) {
                          if (v == 'edit') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EditMenuPage(menuId: d.id),
                              ),
                            );
                          } else if (v == 'delete') {
                            _deleteMenu(context, d.id);
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'edit', child: Text('Edit')),
                          PopupMenuItem(value: 'delete', child: Text('Delete')),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),

        Padding(
          padding: const EdgeInsets.all(8),
          child: FloatingActionButton(
            backgroundColor: const Color(0xff4C33E0),
            child: const Icon(Icons.add),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddMenuPage()),
            ),
          ),
        ),
      ],
    );
  }
}
