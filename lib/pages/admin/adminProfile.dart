import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminProfilePage extends StatelessWidget {
  const AdminProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Column(
      children: [
        AppBar(
          title: const Text("Profile"),
          backgroundColor: const Color(0xff4C33E0),
          automaticallyImplyLeading: false,
        ),

        Expanded(
          child: Container(
            width: double.infinity,
            color: const Color(0xff4C33E0),
            child: Column(
              children: [
                const SizedBox(height: 30),

                CircleAvatar(
                  radius: 50,
                  backgroundImage: AssetImage("assets/images/admin.png"),
                ),

                const SizedBox(height: 20),

                _buildBox(user?.displayName ?? "Admin"),
                const SizedBox(height: 12),
                _buildBox(user?.email ?? "-"),

                const SizedBox(height: 25),

                GestureDetector(
                  onTap: () async {
                    await FirebaseAuth.instance.signOut();
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/login',
                      (r) => false,
                    );
                  },
                  child: _buildLogout(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBox(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15),
      width: 300,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(40),
      ),
      child: Center(child: Text(text, style: const TextStyle(fontSize: 18))),
    );
  }

  Widget _buildLogout() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15),
      width: 300,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(40),
      ),
      child: const Center(
        child: Text(
          "Log Out",
          style: TextStyle(
            color: Color(0xff4C33E0),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
