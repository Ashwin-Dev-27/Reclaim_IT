import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/item_controller.dart';
import '../../controllers/notification_controller.dart';
import '../../controllers/theme_controller.dart';
import '../user/friends_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final itemCtrl = Get.find<ItemController>();
    final notifCtrl = Get.find<NotificationController>();
    final email = auth.currentUserEmail;

    return Scaffold(
      body: Obx(() {
        final myItems = itemCtrl.items
            .where((i) => i.postedByEmail == email)
            .toList();

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 160,
              pinned: true,
              backgroundColor: Colors.indigo,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.indigo, Color(0xFF5C6BC0)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: () async {
                          final picker = ImagePicker();
                          final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
                          if (picked != null) {
                            auth.uploadProfilePicture(picked.path);
                          }
                        },
                        child: Stack(
                          children: [
                            CircleAvatar(
                              radius: 38,
                              backgroundColor: Colors.white.withValues(alpha: 0.3),
                              backgroundImage: auth.userProfile.value.profilePictureUrl.isNotEmpty
                                  ? NetworkImage(auth.userProfile.value.profilePictureUrl)
                                  : null,
                              child: auth.userProfile.value.profilePictureUrl.isEmpty
                                  ? Text(
                                      auth.userProfile.value.name.isNotEmpty 
                                          ? auth.userProfile.value.name[0].toUpperCase() 
                                          : (email.isNotEmpty ? email[0].toUpperCase() : '?'),
                                      style: const TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white),
                                    )
                                  : null,
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.indigoAccent,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.camera_alt, size: 14, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (auth.isLoading.value) 
                        const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                        ),
                      const SizedBox(height: 6),
                      Text(
                        auth.userProfile.value.name.isNotEmpty 
                            ? auth.userProfile.value.name 
                            : 'Student',
                        style: const TextStyle(
                            color: Colors.white, 
                            fontSize: 18, 
                            fontWeight: FontWeight.bold),
                      ),
                      if (auth.userProfile.value.regNumber.isNotEmpty)
                        Text(
                          auth.userProfile.value.regNumber,
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8), 
                              fontSize: 13),
                        ),
                      Text(
                        auth.userProfile.value.branch.isNotEmpty 
                            ? '${auth.userProfile.value.branch} • Batch ${auth.userProfile.value.batchYear}' 
                            : 'Branch • Batch Year',
                        style: TextStyle(
                            color: Colors.indigo.shade100, fontSize: 14),
                      ),
                      Text(
                        email,
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8), 
                            fontSize: 13),
                      ),
                      if (auth.userProfile.value.phone.isNotEmpty)
                        Text(
                          auth.userProfile.value.phone,
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8), 
                              fontSize: 13),
                        ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.edit, size: 16, color: Colors.white),
                        label: const Text('Edit Profile', style: TextStyle(color: Colors.white)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.white70),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => _showEditProfileDialog(context, auth),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout, color: Colors.white),
                  onPressed: () => auth.logout(),
                ),
              ],
            ),

            // Theme Toggle
            SliverToBoxAdapter(
              child: Card(
                margin: const EdgeInsets.only(left: 16, right: 16, top: 16),
                child: Obx(() {
                  final themeCtrl = Get.find<ThemeController>();
                  return SwitchListTile(
                    title: const Text('Dark Mode', style: TextStyle(fontWeight: FontWeight.bold)),
                    secondary: Icon(themeCtrl.isDarkMode.value ? Icons.dark_mode : Icons.light_mode, color: Colors.indigo),
                    value: themeCtrl.isDarkMode.value,
                    onChanged: (val) => themeCtrl.toggleTheme(),
                  );
                }),
              ),
            ),

            // Stats bar
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 8)
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _stat(
                      myItems.where((i) => i.type == 'Lost').length.toString(),
                      'Lost Reports',
                      Colors.redAccent,
                    ),
                    _stat(
                      myItems.where((i) => i.type == 'Found').length.toString(),
                      'Found Reports',
                      Colors.green,
                    ),
                    _stat(
                      myItems
                          .where((i) => i.status == 'resolved')
                          .length
                          .toString(),
                      'Resolved',
                      Colors.indigo,
                    ),
                    _stat(
                      notifCtrl.unreadCount(email).toString(),
                      'Notifications',
                      Colors.orange,
                    ),
                  ],
                ),
              ),
            ),

            // My Friends Section
            SliverToBoxAdapter(
              child: Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: const Icon(Icons.people_alt, color: Colors.indigo),
                  title: const Text('My Friends', style: TextStyle(fontWeight: FontWeight.bold)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Get.to(() => const FriendsScreen()),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 8)),

            // My posts title
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('My Posts',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 8)),

            if (myItems.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text('No posts yet.',
                        style: TextStyle(color: Colors.grey)),
                  ),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = myItems[index];
                    final tagColor =
                        item.type == 'Lost' ? Colors.redAccent : Colors.green;
                    return Dismissible(
                      key: Key(item.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        color: Colors.red,
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      confirmDismiss: (_) async {
                        return await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Delete Post'),
                            content: const Text(
                                'Are you sure you want to delete this post?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Delete',
                                    style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          ),
                        );
                      },
                      onDismissed: (_) {
                        itemCtrl.removeItem(item.id);
                      },
                      child: Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          leading: Container(
                            width: 50,
                            height: 50,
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
                          title: Text('${item.type}: ${item.name}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold)),
                          subtitle: Text(
                              DateFormat('MMM d, y').format(item.timestamp)),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: tagColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              item.status.toUpperCase(),
                              style: TextStyle(
                                  fontSize: 11,
                                  color: tagColor,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                  childCount: myItems.length,
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        );
      }),
    );
  }

  Widget _stat(String value, String label, Color color) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 2),
        Text(label,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
            textAlign: TextAlign.center),
      ],
    );
  }

  void _showEditProfileDialog(BuildContext context, AuthController auth) {
    final user = auth.userProfile.value;
    final nameCtrl = TextEditingController(text: user.name);
    final phoneCtrl = TextEditingController(text: user.phone);
    final branchCtrl = TextEditingController(text: user.branch);
    final batchCtrl = TextEditingController(text: user.batchYear);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full Name')),
              const SizedBox(height: 10),
              TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Phone Number')),
              const SizedBox(height: 10),
              TextField(controller: branchCtrl, decoration: const InputDecoration(labelText: 'Branch (e.g. CSE)')),
              const SizedBox(height: 10),
              TextField(controller: batchCtrl, decoration: const InputDecoration(labelText: 'Batch Year (e.g. 2026)')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await auth.updateProfile(
                name: nameCtrl.text.trim(),
                phone: phoneCtrl.text.trim(),
                branch: branchCtrl.text.trim(),
                batchYear: batchCtrl.text.trim(),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
