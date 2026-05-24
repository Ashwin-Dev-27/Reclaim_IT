import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/chat_controller.dart';
import '../../controllers/item_controller.dart';
import '../chat/chat_screen.dart';

class ChatsListScreen extends StatelessWidget {
  const ChatsListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final chatCtrl = Get.find<ChatController>();
    final itemCtrl = Get.find<ItemController>();
    final currentEmail = Get.find<AuthController>().currentUserEmail;

    return Obx(() {
      // Trigger rebuild when messages change
      chatCtrl.messages.length;

      final convs = chatCtrl.getConversationsForUser(currentEmail);
      if (convs.isEmpty) {
        return const Center(
          child: Text(
            'No conversations yet.\nTap an item to start chatting!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        );
      }

      return ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: convs.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final conv = convs[index];
          final itemId = conv['itemId']!;
          final otherEmail = conv['otherEmail']!;
          final lastMsg = conv['lastMessage']!;
          final ts = DateTime.parse(conv['lastTimestamp']!);
          final timeStr = DateFormat('MMM d, h:mm a').format(ts);

          final item = itemCtrl.items.firstWhereOrNull((i) => i.id == itemId);

          return ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            leading: CircleAvatar(
              backgroundColor: Colors.indigo.withValues(alpha: 0.15),
              child: Text(
                otherEmail.isNotEmpty ? otherEmail[0].toUpperCase() : '?',
                style: const TextStyle(
                    color: Colors.indigo, fontWeight: FontWeight.bold),
              ),
            ),
            title: Text(otherEmail,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (item != null)
                  Text('Re: ${item.name}',
                      style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[500],
                          fontStyle: FontStyle.italic)),
                Text(lastMsg,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13)),
              ],
            ),
            trailing: Text(timeStr,
                style:
                    const TextStyle(fontSize: 11, color: Colors.grey)),
            onTap: () {
              if (item != null) {
                Get.to(() => ChatScreen(item: item, otherEmail: otherEmail));
              }
            },
          );
        },
      );
    });
  }
}
