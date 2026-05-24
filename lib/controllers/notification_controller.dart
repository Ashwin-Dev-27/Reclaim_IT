import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../models/notification_model.dart';
import '../services/supabase_service.dart';
import 'auth_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class NotificationController extends GetxController {
  final _storage = GetStorage();
  RxList<NotificationModel> notifications = <NotificationModel>[].obs;

  RealtimeChannel? _channel;

  @override
  void onInit() {
    super.onInit();
    loadNotifications();
    _syncFromSupabase();
    _subscribeRealtime();
  }

  @override
  void onClose() {
    _channel?.unsubscribe();
    super.onClose();
  }

  void _subscribeRealtime() {
    _channel = SupabaseService.client
        .channel('notifs_realtime')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'notifications',
          callback: (payload) async {
            await _syncFromSupabase();
          },
        )
        .subscribe();
  }

  Future<void> _syncFromSupabase() async {
    try {
      final auth = Get.find<AuthController>();
      final email = auth.currentUserEmail;
      if (email.isEmpty) return;
      
      final remote = await SupabaseService.fetchNotifications(email);
      if (remote.isNotEmpty) {
        notifications.value = remote.map((e) => NotificationModel.fromJson(e)).toList();
        saveNotifications();
      }
    } catch (_) {}
  }

  void loadNotifications() {
    final List<dynamic>? stored =
        _storage.read<List<dynamic>>('notifications');
    if (stored != null) {
      notifications.value = stored
          .map((e) => NotificationModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
  }

  void saveNotifications() {
    _storage.write(
        'notifications', notifications.map((n) => n.toJson()).toList());
  }

  void addNotification({
    required String userEmail,
    required String title,
    required String body,
  }) {
    final n = NotificationModel(
      id: const Uuid().v4(),
      userEmail: userEmail,
      title: title,
      body: body,
      timestamp: DateTime.now(),
    );
    notifications.insert(0, n);
    saveNotifications();
    SupabaseService.insertNotification(n.toJson());
  }

  List<NotificationModel> getForUser(String userEmail) {
    return notifications.where((n) => n.userEmail == userEmail).toList();
  }

  int unreadCount(String userEmail) {
    return notifications
        .where((n) => n.userEmail == userEmail && !n.isRead)
        .length;
  }

  void markAllRead(String userEmail) {
    for (final n in notifications) {
      if (n.userEmail == userEmail) n.isRead = true;
    }
    notifications.refresh();
    saveNotifications();
  }
}
