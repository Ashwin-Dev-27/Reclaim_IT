import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/notification_controller.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final notifCtrl = Get.find<NotificationController>();
    final email = Get.find<AuthController>().currentUserEmail;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () => notifCtrl.markAllRead(email),
            child: const Text('Mark all read',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Obx(() {
        final notifs = notifCtrl.getForUser(email);
        if (notifs.isEmpty) {
          return const Center(
            child: Text('No notifications yet.',
                style: TextStyle(color: Colors.grey)),
          );
        }
        return ListView.separated(
          itemCount: notifs.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final n = notifs[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundColor:
                    n.isRead ? Colors.grey[200] : Colors.indigo.withValues(alpha: 0.15),
                child: Icon(
                  Icons.notifications,
                  color: n.isRead ? Colors.grey : Colors.indigo,
                ),
              ),
              title: Text(n.title,
                  style: TextStyle(
                      fontWeight:
                          n.isRead ? FontWeight.normal : FontWeight.bold)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(n.body),
                  const SizedBox(height: 2),
                  Text(
                    DateFormat('MMM d, h:mm a').format(n.timestamp),
                    style:
                        const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
              onTap: () {
                n.isRead = true;
                notifCtrl.notifications.refresh();
                notifCtrl.saveNotifications();
              },
            );
          },
        );
      }),
    );
  }
}
