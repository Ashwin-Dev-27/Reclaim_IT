import 'dart:async';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/message_model.dart';
import '../services/supabase_service.dart';
import 'auth_controller.dart';
import 'package:uuid/uuid.dart';

class ChatController extends GetxController {
  RxList<MessageModel> messages = <MessageModel>[].obs;
  Timer? _pollTimer;
  RealtimeChannel? _channel;

  @override
  void onInit() {
    super.onInit();
    // Fetch initial messages
    _refreshAllMessages();
    
    // Subscribe to global real-time messages
    _channel = SupabaseService.client
        .channel('messages_realtime')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'messages',
          callback: (payload) async {
            // Instantly refresh when any message changes
            await _refreshAllMessages();
          },
        )
        .subscribe();
  }

  @override
  void onClose() {
    _channel?.unsubscribe();
    _pollTimer?.cancel();
    super.onClose();
  }

  // ── Fetch all messages for a user and refresh list ──
  Future<void> refreshForUser(String userEmail) async {
    if (userEmail.isEmpty) return;
    final remote =
        await SupabaseService.fetchAllMessagesForUser(userEmail);
    if (remote.isEmpty) return;
    final incoming =
        remote.map((e) => MessageModel.fromJson(e)).toList();
    // Merge: keep existing + add any new by id
    final existingIds = {for (var m in messages) m.id};
    bool changed = false;
    for (final msg in incoming) {
      if (!existingIds.contains(msg.id)) {
        messages.add(msg);
        changed = true;
      }
    }
    if (changed) {
      messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    }
  }

  Future<void> _refreshAllMessages() async {
    try {
      final auth = Get.find<AuthController>();
      final email = auth.currentUserEmail;
      await refreshForUser(email);
    } catch (_) {}
  }

  void sendMessage({
    required String itemId,
    required String senderEmail,
    required String receiverEmail,
    required String text,
  }) {
    final msg = MessageModel(
      id: const Uuid().v4(),
      itemId: itemId,
      senderEmail: senderEmail,
      receiverEmail: receiverEmail,
      text: text,
      timestamp: DateTime.now(),
    );
    // Optimistically add to local list
    messages.add(msg);
    // Push to Supabase
    SupabaseService.sendMessage({
      'id': msg.id,
      'item_id': msg.itemId,
      'sender_email': msg.senderEmail,
      'receiver_email': msg.receiverEmail,
      'text': msg.text,
      'timestamp': msg.timestamp.toIso8601String(),
    });
  }

  /// Refresh messages for a specific item conversation from Supabase
  Future<void> refreshForItem(String itemId) async {
    final auth = Get.find<AuthController>();
    final email = auth.currentUserEmail;
    final remote = await SupabaseService.fetchMessages(itemId, email);
    if (remote.isEmpty) return;
    final incoming = remote.map((e) => MessageModel.fromJson(e)).toList();
    final existingIds = {for (var m in messages) m.id};
    bool changed = false;
    for (final msg in incoming) {
      if (!existingIds.contains(msg.id)) {
        messages.add(msg);
        changed = true;
      }
    }
    if (changed) {
      messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    }
  }

  /// Get all messages for a specific item conversation
  List<MessageModel> getMessagesForItem(String itemId, String otherEmail) {
    final auth = Get.find<AuthController>();
    final email = auth.currentUserEmail;
    return messages.where((m) {
      if (m.itemId != itemId) return false;
      bool isBetweenUs = (m.senderEmail == email && m.receiverEmail == otherEmail) ||
                         (m.senderEmail == otherEmail && m.receiverEmail == email);
      return isBetweenUs;
    }).toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
  }

  /// Get unique conversations for a user (grouped by item + other person)
  List<Map<String, String>> getConversationsForUser(String userEmail) {
    final Map<String, Map<String, String>> convMap = {};
    for (final msg in messages) {
      if (msg.senderEmail == userEmail || msg.receiverEmail == userEmail) {
        final otherEmail = msg.senderEmail == userEmail
            ? msg.receiverEmail
            : msg.senderEmail;
        final key = '${msg.itemId}_$otherEmail';
        convMap[key] = {
          'itemId': msg.itemId,
          'otherEmail': otherEmail,
          'lastMessage': msg.text,
          'lastTimestamp': msg.timestamp.toIso8601String(),
        };
      }
    }
    return convMap.values.toList();
  }
}
