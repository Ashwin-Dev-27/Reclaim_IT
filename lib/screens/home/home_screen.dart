import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:io';
import '../../controllers/auth_controller.dart';
import '../../controllers/item_controller.dart';
import '../../controllers/notification_controller.dart';
import '../../models/item_model.dart';
import '../../services/connectivity_service.dart';
import '../report/report_item_screen.dart';
import '../item/item_detail_screen.dart';
import 'search_screen.dart';
import '../chat/chats_list_screen.dart';
import '../profile/profile_screen.dart';
import '../user/user_search_screen.dart';
import '../user/leaderboard_screen.dart';
import '../notifications/notifications_screen.dart';
import '../admin/admin_panel_screen.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const HomeContent(),
    const SearchScreen(),
    const ChatsListScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final notifCtrl = Get.find<NotificationController>();
    final auth = Get.find<AuthController>();
    final connectivity = Get.find<ConnectivityService>();

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Row(
          children: [
            Image.asset('assets/app_icon.png', height: 32, width: 32),
            const SizedBox(width: 8),
            Text(
              'ReclaimIt',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 22,
                color: Colors.white,
                shadows: [
                  Shadow(color: Colors.indigo.shade900, offset: const Offset(1, 1), blurRadius: 1),
                  Shadow(color: Colors.indigo.shade800, offset: const Offset(2, 2), blurRadius: 2),
                  Shadow(color: Colors.indigo.shade700, offset: const Offset(3, 3), blurRadius: 3),
                ],
              ),
            ),
          ],
        ),
        actions: [
          // Styled Karma Button
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Colors.amber, Colors.orange]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: IconButton(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              constraints: const BoxConstraints(),
              icon: const Row(
                children: [
                  Icon(Icons.stars, color: Colors.white, size: 20),
                  SizedBox(width: 4),
                  Text('Karma', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                ],
              ),
              tooltip: 'Karma Leaderboard',
              onPressed: () => Get.to(() => const LeaderboardScreen()),
            ),
          ),
          // Styled Find Users Button
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.purple.shade400, Colors.deepPurple]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: IconButton(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              constraints: const BoxConstraints(),
              icon: const Row(
                children: [
                  Icon(Icons.person_search, color: Colors.white, size: 20),
                  SizedBox(width: 4),
                  Text('Find', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                ],
              ),
              tooltip: 'Find Users',
              onPressed: () => Get.to(() => const UserSearchScreen()),
            ),
          ),
          // Notifications bell with badge
          Obx(() {
            final unread = notifCtrl.unreadCount(auth.currentUserEmail);
            return Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () => Get.to(() => const NotificationsScreen()),
                ),
                if (unread > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                          color: Colors.red, shape: BoxShape.circle),
                      child: Center(
                        child: Text(
                          '$unread',
                          style: const TextStyle(
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          }),
          // Admin panel (shown only for admin@reclaimit.com)
          Obx(() {
            if (auth.currentUserEmail == 'admin@reclaimit.com') {
              return IconButton(
                icon: const Icon(Icons.admin_panel_settings),
                onPressed: () => Get.to(() => const AdminPanelScreen()),
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
      body: Column(
        children: [
          // ── Internet connectivity banner ──
          Obx(() {
            if (!connectivity.isConnected.value) {
              return Container(
                width: double.infinity,
                color: Colors.red[700],
                padding:
                    const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                child: const Row(
                  children: [
                    Icon(Icons.wifi_off, color: Colors.white, size: 16),
                    SizedBox(width: 8),
                    Text(
                      'No internet connection',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          }),
          Expanded(child: _pages[_currentIndex]),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showReportOptions(context),
        backgroundColor: Colors.indigo,
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.indigo,
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'Chats'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  void _showReportOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('What do you want to report?',
                  style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildOptionCard(context,
                      title: 'Lost Item',
                      icon: Icons.search_off,
                      color: Colors.redAccent,
                      onTap: () {
                        Navigator.pop(context);
                        Get.to(() => const ReportItemScreen(type: 'Lost'));
                      }),
                  _buildOptionCard(context,
                      title: 'Found Item',
                      icon: Icons.check_circle_outline,
                      color: Colors.green,
                      onTap: () {
                        Navigator.pop(context);
                        Get.to(() => const ReportItemScreen(type: 'Found'));
                      }),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOptionCard(BuildContext context,
      {required String title,
      required IconData icon,
      required Color color,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(height: 8),
            Text(title,
                style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────── HomeContent ───────────────────────────

class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  String _filter = 'All'; // 'All', 'Lost', 'Found'

  Color _statusColor(String status) {
    switch (status) {
      case 'claimed':
        return Colors.amber;
      case 'resolved':
        return Colors.grey;
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final itemCtrl = Get.find<ItemController>();

    return Column(
      children: [
        // ── Filter chips ──
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: ['All', 'Lost', 'Found'].map((f) {
              final active = _filter == f;
              final chipColor = f == 'Lost'
                  ? Colors.redAccent
                  : f == 'Found'
                      ? Colors.green
                      : const Color(0xFF4F46E5);
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _filter = f),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: active
                          ? chipColor
                          : chipColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border:
                          Border.all(color: chipColor.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      f,
                      style: TextStyle(
                          color: active ? Colors.white : chipColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 13),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        // ── Item list ──
        Expanded(
          child: Obx(() {
            var displayItems = itemCtrl.items
                .where((i) => i.status != 'removed')
                .toList();
            if (_filter != 'All') {
              displayItems =
                  displayItems.where((i) => i.type == _filter).toList();
            }

            if (displayItems.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.inbox_outlined,
                        size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 12),
                    Text(
                      _filter == 'All'
                          ? 'No items reported yet.\nTap + to add one!'
                          : 'No ${_filter.toLowerCase()} items.',
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(color: Colors.grey[500], fontSize: 15),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              color: const Color(0xFF4F46E5),
              onRefresh: () => itemCtrl.loadItems(),
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                itemCount: displayItems.length,
                itemBuilder: (context, index) {
                  final item = displayItems[index];
                  return _ItemCard(
                      item: item, statusColor: _statusColor(item.status));
                },
              ),
            );
          }),
        ),
      ],
    );
  }
}

// ─────────────────────────── ItemCard ──────────────────────────────

class _ItemCard extends StatelessWidget {
  final ItemModel item;
  final Color statusColor;
  const _ItemCard({required this.item, required this.statusColor});

  @override
  Widget build(BuildContext context) {
    final tagColor = item.type == 'Lost' ? Colors.redAccent : Colors.green;
    final formattedDate =
        DateFormat('MMM d, yyyy · h:mm a').format(item.timestamp);

    return GestureDetector(
      onTap: () => Get.to(() => ItemDetailScreen(item: item)),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image with type badge ──
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16)),
                  child: _buildImage(item.imagePath),
                ),
                // Type badge
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: tagColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      item.type.toUpperCase(),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                // Status badge
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      item.status.toUpperCase(),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),

            // ── Details ──
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Item name
                  Text(
                    item.name,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E1B4B)),
                  ),
                  const SizedBox(height: 6),

                  // Category
                  Text(
                    item.category,
                    style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                        letterSpacing: 0.5),
                  ),
                  const SizedBox(height: 10),

                  // Reporter info
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _infoRow(Icons.person_outline,
                            item.postedByName.isNotEmpty
                                ? item.postedByName
                                : item.postedByEmail,
                            bold: true),
                        if (item.postedByReg.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          _infoRow(Icons.badge_outlined, item.postedByReg),
                        ],
                        if (item.postedByBranch.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          _infoRow(Icons.school_outlined, item.postedByBranch),
                        ],
                        const SizedBox(height: 4),
                        _infoRow(Icons.location_on_outlined, item.location),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Timestamp
                  Row(
                    children: [
                      Icon(Icons.access_time,
                          size: 13, color: Colors.grey[400]),
                      const SizedBox(width: 4),
                      Text(
                        formattedDate,
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text, {bool bold = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: const Color(0xFF6366F1)),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: const Color(0xFF374151),
              fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImage(String imagePath) {
    if (imagePath.isEmpty) {
      return Container(
        height: 160,
        color: const Color(0xFFF3F4F6),
        child: const Center(
          child: Icon(Icons.image_outlined, size: 50, color: Colors.grey),
        ),
      );
    }
    if (imagePath.startsWith('http')) {
      return Image.network(
        imagePath,
        height: 160,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          height: 160,
          color: const Color(0xFFF3F4F6),
          child:
              const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
        ),
      );
    }
    if (File(imagePath).existsSync()) {
      return Image.file(File(imagePath),
          height: 160, width: double.infinity, fit: BoxFit.cover);
    }
    return Container(
      height: 160,
      color: const Color(0xFFF3F4F6),
      child: const Center(
          child: Icon(Icons.image_not_supported, color: Colors.grey)),
    );
  }
}

