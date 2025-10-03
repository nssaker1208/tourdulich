import 'package:flutter/material.dart';
import 'package:convex_bottom_bar/convex_bottom_bar.dart';

import 'home_content.dart';
import 'uu_dai_screen.dart';
import 'tour_screen.dart';
import 'tin_tuc_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeContent(),
    const UuDaiScreen(),
    const TourScreen(),
    const TinTucScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        transitionBuilder: (child, animation) {
          final offsetAnimation = Tween<Offset>(
            begin: const Offset(0.1, 0),
            end: Offset.zero,
          ).animate(animation);

          return SlideTransition(
            position: offsetAnimation,
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        child: _screens[_currentIndex],
      ),
      bottomNavigationBar: ConvexAppBar(
        backgroundColor: Colors.blue,
        style:
            TabStyle.react, // có thể đổi sang TabStyle.fixed / TabStyle.titled
        items: const [
          TabItem(icon: Icons.home, title: "Trang Chủ"),
          TabItem(icon: Icons.local_offer, title: "Ưu Đãi"),
          TabItem(icon: Icons.card_travel, title: "Tour"),
          TabItem(icon: Icons.article, title: "Tin Tức"),
          TabItem(icon: Icons.person, title: "Profile"),
        ],
        initialActiveIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }

  PreferredSizeWidget? _buildAppBar() {
    switch (_currentIndex) {
      case 0:
        // AppBar được thiết kế lại cho Trang Chủ
        return AppBar(
          elevation: 0, // Bỏ đổ bóng để liền mạch hơn
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0077FF), Color(0xFF00B2FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          title: Row(
            children: [
              const Icon(Icons.tour, color: Colors.white),
              const SizedBox(width: 8),
              const Text(
                "House Tour",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.search, color: Colors.white, size: 28),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.notifications_none, color: Colors.white, size: 28),
              onPressed: () {},
            ),
            const SizedBox(width: 8),
          ],
        );
      case 1:
        return AppBar(
          title: const Text("Ưu Đãi"),
          backgroundColor: Colors.orange,
        );
      case 2:
        return AppBar(
          title: const Text("Danh Sách Tour"),
          backgroundColor: Colors.green,
        );
      case 3:
        return AppBar(
          title: const Text("Tin Tức"),
          backgroundColor: Colors.red,
        );
      case 4:
        return AppBar(
          title: const Text("Profile"),
          backgroundColor: Colors.purple,
        );
      default:
        return null;
    }
  }
}