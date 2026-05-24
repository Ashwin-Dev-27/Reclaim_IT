import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:io';
import 'package:intl/intl.dart';
import '../../controllers/item_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/notification_controller.dart';
import '../../services/supabase_service.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({Key? key}) : super(key: key);

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    final itemCtrl = Get.find<ItemController>();
    final notifCtrl = Get.find<NotificationController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Log Out',
            onPressed: () {
              Get.find<AuthController>().logout();
            },
          )
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'All Posts'),
            Tab(text: 'Users'),
            Tab(text: 'Notifications'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          // ── All Posts ──
          Obx(() {
            if (itemCtrl.items.isEmpty) {
              return const Center(child: Text('No posts yet.'));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: itemCtrl.items.length,
              itemBuilder: (context, index) {
                final item = itemCtrl.items[index];
                final tagColor =
                    item.type == 'Lost' ? Colors.redAccent : Colors.green;
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: item.imagePath.isNotEmpty &&
                                      File(item.imagePath).existsSync()
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.file(File(item.imagePath),
                                          fit: BoxFit.cover))
                                  : const Icon(Icons.image, color: Colors.grey),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${item.type}: ${item.name}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15)),
                                  Text(item.postedByEmail,
                                      style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 12)),
                                  Text(
                                      DateFormat('MMM d, y')
                                          .format(item.timestamp),
                                      style: const TextStyle(
                                          color: Colors.grey, fontSize: 11)),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: tagColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(item.status.toUpperCase(),
                                  style: TextStyle(
                                      fontSize: 10,
                                      color: tagColor,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            OutlinedButton.icon(
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.red),
                              label: const Text('Remove',
                                  style: TextStyle(color: Colors.red)),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Colors.red),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                              ),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Remove Post'),
                                    content: const Text(
                                        'Remove this post as admin?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx),
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          // Notify poster
                                          notifCtrl.addNotification(
                                            userEmail: item.postedByEmail,
                                            title: 'Post Removed by Admin',
                                            body:
                                                'Your post "${item.name}" was removed by admin.',
                                          );
                                          itemCtrl.removeItem(item.id);
                                          Navigator.pop(ctx);
                                          Get.snackbar('Done',
                                              'Post removed successfully.');
                                        },
                                        child: const Text('Remove',
                                            style:
                                                TextStyle(color: Colors.red)),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }),

          // ── Users ──
          FutureBuilder<List<Map<String, dynamic>>>(
            future: SupabaseService.fetchAllUsers(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('No users found.'));
              }
              final users = snapshot.data!;
              return Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.indigo.withValues(alpha: 0.1),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Registered Users:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text('${users.length}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.indigo)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: users.length,
                      itemBuilder: (context, index) {
                        final u = users[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: ListTile(
                            onTap: () => _showUserDetail(context, u, itemCtrl),
                            leading: CircleAvatar(
                              backgroundColor: Colors.indigo.withValues(alpha: 0.2),
                              backgroundImage: u['profile_picture_url'] != null && u['profile_picture_url'].isNotEmpty
                                  ? NetworkImage(u['profile_picture_url'])
                                  : null,
                              child: u['profile_picture_url'] == null || u['profile_picture_url'].isEmpty
                                  ? const Icon(Icons.person, color: Colors.indigo)
                                  : null,
                            ),
                            title: Text(u['name'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(u['email'] ?? ''),
                                if (u['reg_number'] != null && u['reg_number'].isNotEmpty)
                                  Text('Reg: ${u['reg_number']}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                const SizedBox(height: 4),
                                Obx(() {
                                  final userPosts = itemCtrl.items.where((i) => i.postedByEmail == u['email']).length;
                                  return Text('Activity: $userPosts items reported', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.indigo));
                                }),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
          
          // ── All Notifications ──
          Obx(() {
            final notifs = notifCtrl.notifications;
            if (notifs.isEmpty) {
              return const Center(child: Text('No notifications.'));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: notifs.length,
              itemBuilder: (context, index) {
                final n = notifs[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.notifications_active,
                        color: Colors.indigo),
                    title: Text(n.title,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(n.body),
                        Text('To: ${n.userEmail}',
                            style: const TextStyle(
                                fontSize: 11, color: Colors.grey)),
                      ],
                    ),
                    trailing: Text(
                        DateFormat('MMM d').format(n.timestamp),
                        style: const TextStyle(
                            fontSize: 11, color: Colors.grey)),
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }

  void _showUserDetail(BuildContext context, Map<String, dynamic> user, ItemController itemCtrl) {
    final userEmail = user['email'];
    final userPosts = itemCtrl.items.where((i) => i.postedByEmail == userEmail).toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return FractionallySizedBox(
          heightFactor: 0.8,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.indigo.withValues(alpha: 0.2),
                      backgroundImage: user['profile_picture_url'] != null && user['profile_picture_url'].isNotEmpty
                          ? NetworkImage(user['profile_picture_url'])
                          : null,
                      child: user['profile_picture_url'] == null || user['profile_picture_url'].isEmpty
                          ? const Icon(Icons.person, size: 30, color: Colors.indigo)
                          : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user['name'] ?? 'Unknown', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          Text(user['email'] ?? '', style: const TextStyle(color: Colors.grey)),
                          Text('Reg: ${user['reg_number'] ?? 'N/A'}', style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 32),
                Text('User Posts (${userPosts.length})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Expanded(
                  child: userPosts.isEmpty
                      ? const Center(child: Text('This user has not posted anything.'))
                      : ListView.builder(
                          itemCount: userPosts.length,
                          itemBuilder: (ctx, i) {
                            final p = userPosts[i];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: p.imagePath.isNotEmpty && File(p.imagePath).existsSync()
                                    ? Image.file(File(p.imagePath), width: 50, height: 50, fit: BoxFit.cover)
                                    : const Icon(Icons.image, size: 40, color: Colors.grey),
                                title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text('${p.type} • ${p.status.toUpperCase()}'),
                                trailing: Text(DateFormat('MMM d').format(p.timestamp), style: const TextStyle(fontSize: 12, color: Colors.grey)),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
