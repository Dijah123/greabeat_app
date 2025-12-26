import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:grabeat_app/pages/driver/driver_main_page.dart';
import 'package:grabeat_app/pages/driver/driver_profile.dart';

// USER PAGES
import 'package:grabeat_app/pages/orderHistoris.dart';
import 'pages/menu.dart';
import 'pages/cart.dart';
import 'pages/profile.dart';
import 'pages/splashscreen.dart';
import 'pages/login.dart';
import 'pages/register.dart';

// ADMIN PAGES
import 'pages/admin/adminMenu.dart';
import 'pages/admin/addMenu.dart';
import 'pages/admin/editMenu.dart';
import 'pages/admin/adminProfile.dart';
import 'pages/admin/addOrderAdmin.dart';
import 'pages/admin/menu_admin.dart';
import 'pages/admin/adminOrder.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const GrabEatApp());
}

class GrabEatApp extends StatelessWidget {
  const GrabEatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GrabEat',
      theme: ThemeData(primaryColor: const Color(0xff4C33E0)),

      initialRoute: '/splash',

      routes: {
        // PUBLIC
        '/splash': (context) => const SplashScreen(),
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/main': (context) => const BottomNavBar(),

        // USER
        "/order-history": (context) => OrderHistoryPage(),

        // ADMIN
        "/admin-menu": (_) => const AdminMenu(),
        "/add-menu": (_) => const AddMenuPage(),
        "/admin-profile": (_) => const AdminProfilePage(),
        "/add-order-admin": (_) => const AddOrderAdminPage(),
        "/admin-orders": (_) => const OrdersAdminPage(),
        "/edit-menu": (context) {
          final menuId = ModalRoute.of(context)!.settings.arguments as String;
          return EditMenuPage(menuId: menuId);
        },
      },
    );
  }
}

// NAVBAR USER
class BottomNavBar extends StatefulWidget {
  const BottomNavBar({super.key});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  int currentIndex = 0;

  final List<Widget> pages = [
    const MenuPage(),
    const CartPage(),
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) => setState(() => currentIndex = index),
        backgroundColor: const Color(0xff4C33E0),
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.fastfood), label: 'Menu'),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Cart',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
