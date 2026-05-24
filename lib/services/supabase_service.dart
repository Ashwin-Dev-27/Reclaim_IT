import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import 'package:uuid/uuid.dart';

/// Central Supabase client wrapper.
class SupabaseService {
  static const String supabaseUrl = 'https://rccfdbaivejlmowugiwx.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJjY2ZkYmFpdmVqbG1vd3VnaXd4Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzkzMDY3NzcsImV4cCI6MjA5NDg4Mjc3N30.c69jv4lO8XEy3i6ft0ginJBhg3ADAmcVPwolU5ZpzZ0';

  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> init() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }

  // ─── Upload image to Supabase Storage, return public URL ──────────────
  static Future<String?> uploadImage(File imageFile, String folder) async {
    try {
      final fileName = '$folder/${DateTime.now().microsecondsSinceEpoch}.jpg';
      await client.storage
          .from('reclaimit-images')
          .upload(fileName, imageFile,
              fileOptions:
                  const FileOptions(contentType: 'image/jpeg', upsert: true));
      return client.storage.from('reclaimit-images').getPublicUrl(fileName);
    } catch (e) {
      return null;
    }
  }

  // ─── Users ─────────────────────────────────────────────────────────────

  /// Save or update a user profile in the 'users' table
  static Future<void> upsertUser(UserModel user) async {
    try {
      await client.from('users').upsert(
            user.toJson(),
            onConflict: 'email',
          );
    } catch (_) {}
  }

  static Future<void> addKarma(String email, int points) async {
    try {
      final user = await fetchUser(email);
      if (user != null) {
        await client.from('users').update({'karma_points': user.karmaPoints + points}).eq('email', email);
      }
    } catch (_) {}
  }

  /// Fetch a user profile by email
  static Future<UserModel?> fetchUser(String email) async {
    try {
      final response = await client
          .from('users')
          .select()
          .eq('email', email)
          .maybeSingle();
      if (response == null) return null;
      return UserModel.fromJson(response);
    } catch (_) {
      return null;
    }
  }

  static Future<List<UserModel>> getTopUsers() async {
    try {
      final response = await client
          .from('users')
          .select()
          .order('karma_points', ascending: false)
          .limit(20);
      return (response as List).map((e) => UserModel.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<List<Map<String, dynamic>>> searchUsers(String query) async {
    if (query.trim().isEmpty) return [];
    try {
      final response = await client
          .from('users')
          .select()
          .or('name.ilike.%$query%,reg_number.ilike.%$query%')
          .limit(20);
      return List<Map<String, dynamic>>.from(response);
    } catch (_) {
      return [];
    }
  }

  // ─── Friends ──────────────────────────────────────────────────────────

  static Future<void> sendFriendRequest(String senderEmail, String receiverEmail) async {
    try {
      await client.from('friends').insert({
        'sender_email': senderEmail,
        'receiver_email': receiverEmail,
        'status': 'pending',
      });
      // Also send a notification to the receiver
      await insertNotification({
        'id': const Uuid().v4(),
        'user_email': receiverEmail,
        'title': 'New Friend Request',
        'body': '$senderEmail sent you a friend request!',
        'is_read': false,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (_) {}
  }

  static Future<void> acceptFriendRequest(String id) async {
    try {
      await client.from('friends').update({'status': 'accepted'}).eq('id', id);
    } catch (_) {}
  }

  static Future<List<Map<String, dynamic>>> getFriendRequests(String myEmail) async {
    try {
      return List<Map<String, dynamic>>.from(await client
          .from('friends')
          .select()
          .eq('receiver_email', myEmail)
          .eq('status', 'pending'));
    } catch (_) {
      return [];
    }
  }

  static Future<List<Map<String, dynamic>>> getFriends(String myEmail) async {
    try {
      return List<Map<String, dynamic>>.from(await client
          .from('friends')
          .select()
          .eq('status', 'accepted')
          .or('sender_email.eq.$myEmail,receiver_email.eq.$myEmail'));
    } catch (_) {
      return [];
    }
  }

  // ─── Items ────────────────────────────────────────────────────────────

  /// Save or update an item in the Supabase 'items' table
  static Future<void> upsertItem(Map<String, dynamic> itemJson) async {
    try {
      final data = Map<String, dynamic>.from(itemJson);
      // Don't send local file paths to Supabase
      final imgPath = data['image_path']?.toString() ?? '';
      if (imgPath.isNotEmpty && !imgPath.startsWith('http')) {
        data['image_path'] = '';
      }
      await client.from('items').upsert(data);
    } catch (e) {
      print('Supabase upsertItem Error: $e');
    }
  }

  /// Fetch all active items from Supabase (newest first)
  static Future<List<Map<String, dynamic>>> fetchItems() async {
    try {
      final response = await client
          .from('items')
          .select()
          .neq('status', 'removed')
          .order('timestamp', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (_) {
      return [];
    }
  }

  // ─── Messages ─────────────────────────────────────────────────────────

  /// Insert a new message row
  static Future<void> sendMessage(Map<String, dynamic> messageJson) async {
    try {
      await client.from('messages').insert(messageJson);
    } catch (_) {}
  }

  /// Insert a new notification row
  static Future<void> insertNotification(Map<String, dynamic> notifJson) async {
    try {
      await client.from('notifications').insert(notifJson);
    } catch (_) {}
  }

  /// Mark notification as read
  static Future<void> markNotificationRead(String id) async {
    try {
      await client.from('notifications').update({'is_read': true}).eq('id', id);
    } catch (_) {}
  }

  /// Fetch all notifications for a user
  static Future<List<Map<String, dynamic>>> fetchNotifications(String userEmail) async {
    try {
      final response = await client
          .from('notifications')
          .select()
          .eq('user_email', userEmail)
          .order('timestamp', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (_) {
      return [];
    }
  }

  /// Fetch all messages for a specific item conversation (oldest first)
  static Future<List<Map<String, dynamic>>> fetchMessages(
      String itemId, String userEmail) async {
    try {
      final response = await client
          .from('messages')
          .select()
          .eq('item_id', itemId)
          .or('sender_email.eq.$userEmail,receiver_email.eq.$userEmail')
          .order('timestamp', ascending: true);
      return List<Map<String, dynamic>>.from(response);
    } catch (_) {
      return [];
    }
  }

  /// Fetch all messages for a user across all conversations
  static Future<List<Map<String, dynamic>>> fetchAllMessagesForUser(
      String email) async {
    try {
      final response = await client
          .from('messages')
          .select()
          .or('sender_email.eq.$email,receiver_email.eq.$email')
          .order('timestamp', ascending: true);
      return List<Map<String, dynamic>>.from(response);
    } catch (_) {
      return [];
    }
  }

  // ─── Analytics / Activity ─────────────────────────────────────────────

  /// Log user activity – upserts by email so only one row per user
  static Future<void> logUserActivity(
      String email, String action, {String regNumber = ''}) async {
    try {
      await client.from('user_activity').upsert(
        {
          'email': email,
          'reg_number': regNumber,
          'action': action,
          'timestamp': DateTime.now().toIso8601String(),
        },
        onConflict: 'email',
      );
    } catch (_) {}
  }

  /// Fetch all users (for Admin Panel)
  static Future<List<Map<String, dynamic>>> fetchAllUsers() async {
    try {
      final response = await client.from('users').select().order('email');
      return List<Map<String, dynamic>>.from(response);
    } catch (_) {
      return [];
    }
  }
}
