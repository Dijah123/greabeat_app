import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DriverProfilePage extends StatelessWidget {
  final User? driver;
  const DriverProfilePage({super.key, required this.driver});

  @override
  Widget build(BuildContext context) {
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

                // Avatar driver
                CircleAvatar(
                  radius: 50,
                  backgroundImage: driver?.photoURL != null
                      ? NetworkImage(driver!.photoURL!)
                      : const AssetImage("assets/images/driver.png")
                            as ImageProvider,
                ),

                const SizedBox(height: 20),

                _buildBox(driver?.displayName ?? "Driver"),
                const SizedBox(height: 12),
                _buildBox(driver?.email ?? "-"),

                const SizedBox(height: 25),

                // Tombol logout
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
