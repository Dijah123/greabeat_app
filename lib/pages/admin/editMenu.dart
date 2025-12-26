// editMenu.dart
import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

class EditMenuPage extends StatefulWidget {
  final String menuId;
  const EditMenuPage({super.key, required this.menuId});

  @override
  State<EditMenuPage> createState() => _EditMenuPageState();
}

class _EditMenuPageState extends State<EditMenuPage> {
  final nameC = TextEditingController();
  final priceC = TextEditingController();
  final descC = TextEditingController();
  File? _file;
  String? _existingUrl;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final doc = await FirebaseFirestore.instance
        .collection('menu')
        .doc(widget.menuId)
        .get();
    if (doc.exists) {
      final d = doc.data()!;
      nameC.text = (d['name'] ?? '').toString();
      priceC.text = (d['price'] ?? 0).toString();
      descC.text = (d['description'] ?? '').toString();
      _existingUrl = (d['imageUrl'] ?? '').toString();
    }
    setState(() => _loading = false);
  }

  Future<void> _pick() async {
    final p = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
    );
    if (p != null) setState(() => _file = File(p.path));
  }

  // 🔥 UPLOAD CLOUDINARY
  Future<String?> uploadToCloudinary(File imageFile) async {
    const cloudName = "dmymigtwv";
    const uploadPreset = "image_upload";

    final url = "https://api.cloudinary.com/v1_1/$cloudName/image/upload";

    final request = http.MultipartRequest("POST", Uri.parse(url))
      ..fields['upload_preset'] = uploadPreset
      ..files.add(await http.MultipartFile.fromPath('file', imageFile.path));

    final response = await request.send();
    final res = await http.Response.fromStream(response);
    final data = jsonDecode(res.body);

    if (response.statusCode == 200) {
      return data["secure_url"];
    } else {
      print("Cloudinary Upload Error: ${res.body}");
      return null;
    }
  }

  Future<void> _save() async {
    setState(() => _loading = true);
    try {
      String url = _existingUrl ?? '';

      // Jika pilih gambar baru → upload Cloudinary
      if (_file != null) {
        final uploaded = await uploadToCloudinary(_file!);
        if (uploaded != null) url = uploaded;
      }

      await FirebaseFirestore.instance
          .collection('menu')
          .doc(widget.menuId)
          .update({
            'name': nameC.text.trim(),
            'price': int.tryParse(priceC.text.trim()) ?? 0,
            'description': descC.text.trim(),
            'imageUrl': url,
            'updated_at': FieldValue.serverTimestamp(),
          });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Menu updated')));

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete menu?'),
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
      await FirebaseFirestore.instance
          .collection('menu')
          .doc(widget.menuId)
          .delete();

      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    nameC.dispose();
    priceC.dispose();
    descC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Menu'),
        backgroundColor: const Color(0xff4C33E0),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pick,
                    child: _file != null
                        ? Image.file(
                            _file!,
                            height: 140,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          )
                        : (_existingUrl != null && _existingUrl!.isNotEmpty)
                        ? Image.network(
                            _existingUrl!,
                            height: 140,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            height: 140,
                            color: Colors.grey[200],
                            child: const Icon(Icons.image, size: 60),
                          ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameC,
                    decoration: const InputDecoration(labelText: 'Name'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: priceC,
                    decoration: const InputDecoration(labelText: 'Price'),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descC,
                    decoration: const InputDecoration(labelText: 'Description'),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff4C33E0),
                    ),
                    child: const Text('Save'),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _delete,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            ),
    );
  }
}
