// addMenu.dart
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class AddMenuPage extends StatefulWidget {
  const AddMenuPage({super.key});

  @override
  State<AddMenuPage> createState() => _AddMenuPageState();
}

class _AddMenuPageState extends State<AddMenuPage> {
  final _formKey = GlobalKey<FormState>();
  final nameC = TextEditingController();
  final priceC = TextEditingController();
  final descC = TextEditingController();
  File? _file;
  bool _loading = false;

  // PICKER
  Future<void> _pick() async {
    final p = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
    );
    if (p != null) setState(() => _file = File(p.path));
  }

  // UPLOAD TO CLOUDINARY
  Future<String?> uploadToCloudinary(File imageFile) async {
    const cloudName = "dmymigtwv";
    const uploadPreset = "image_upload";

    final url = "https://api.cloudinary.com/v1_1/dmymigtwv/image/upload";

    final request = http.MultipartRequest('POST', Uri.parse(url))
      ..fields['upload_preset'] = uploadPreset
      ..files.add(await http.MultipartFile.fromPath('file', imageFile.path));

    final response = await request.send();
    final res = await http.Response.fromStream(response);
    final data = jsonDecode(res.body);

    if (response.statusCode == 200) {
      return data["secure_url"];
    } else {
      print("Cloudinary Error: ${res.body}");
      return null;
    }
  }

  // SAVE MENU
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      String imageUrl = '';

      if (_file != null) {
        imageUrl = await uploadToCloudinary(_file!) ?? '';
      }

      await FirebaseFirestore.instance.collection('menu').add({
        'name': nameC.text.trim(),
        'price': int.tryParse(priceC.text.trim()) ?? 0,
        'description': descC.text.trim(),
        'imageUrl': imageUrl,
        'created_at': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Menu added')));

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _loading = false);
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
        title: const Text('Add Menu'),
        backgroundColor: const Color(0xff4C33E0),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _pick,
                      child: _file == null
                          ? Container(
                              height: 140,
                              color: Colors.grey[200],
                              child: const Center(
                                child: Icon(Icons.image, size: 60),
                              ),
                            )
                          : Image.file(
                              _file!,
                              height: 140,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                    ),
                    const SizedBox(height: 12),

                    TextFormField(
                      controller: nameC,
                      decoration: const InputDecoration(labelText: 'Name'),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Required' : null,
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      controller: priceC,
                      decoration: const InputDecoration(labelText: 'Price'),
                      keyboardType: TextInputType.number,
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Required' : null,
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      controller: descC,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                      ),
                      maxLines: 3,
                    ),

                    const SizedBox(height: 20),

                    ElevatedButton(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff4C33E0),
                        minimumSize: const Size.fromHeight(45),
                      ),
                      child: const Text('Save'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
