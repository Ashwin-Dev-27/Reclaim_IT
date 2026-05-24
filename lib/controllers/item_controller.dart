import 'dart:io';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/item_model.dart';
import '../services/supabase_service.dart';
import 'notification_controller.dart';
import 'auth_controller.dart';

class ItemController extends GetxController {
  final _storage = GetStorage();
  RxList<ItemModel> items = <ItemModel>[].obs;

  RealtimeChannel? _channel;

  @override
  void onInit() {
    super.onInit();
    loadItems();
    _subscribeRealtime();
  }

  @override
  void onClose() {
    _channel?.unsubscribe();
    super.onClose();
  }

  // ── Supabase Realtime subscription – auto-refresh on any change ──
  void _subscribeRealtime() {
    _channel = SupabaseService.client
        .channel('items_realtime')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'items',
          callback: (payload) async {
            // Re-fetch on any insert / update / delete
            await _syncFromSupabase();
          },
        )
        .subscribe();
  }

  // ── Load: try Supabase first, fall back to local cache ──
  Future<void> loadItems() async {
    _loadLocal();
    await _syncFromSupabase();
  }

  void _loadLocal() {
    final stored = _storage.read<List<dynamic>>('items');
    if (stored != null) {
      items.value = stored
          .map((e) => ItemModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
  }

  Future<void> _syncFromSupabase() async {
    final remoteList = await SupabaseService.fetchItems();
    if (remoteList.isEmpty) return;
    
    final myEmail = Get.isRegistered<AuthController>() ? Get.find<AuthController>().currentUserEmail : '';
    final notifCtrl = Get.isRegistered<NotificationController>() ? Get.find<NotificationController>() : null;

    final merged = {for (var i in items) i.id: i};
    for (final remote in remoteList) {
      final remoteId = remote['id'];
      if (!merged.containsKey(remoteId)) {
        // Brand new item from remote
        final newItem = ItemModel.fromJson(remote);
        merged[remoteId] = newItem;

        // Smart Matching Algorithm
        if (myEmail.isNotEmpty && notifCtrl != null && newItem.postedByEmail != myEmail) {
          for (final myItem in items.where((i) => i.postedByEmail == myEmail && i.status == 'open')) {
            if (myItem.category == newItem.category && myItem.type != newItem.type) {
              final myNameTokens = myItem.name.toLowerCase().split(' ');
              final newName = newItem.name.toLowerCase();
              if (myNameTokens.any((token) => token.length > 2 && newName.contains(token))) {
                notifCtrl.addNotification(
                  userEmail: myEmail,
                  title: 'Potential Match Found! 🔍',
                  body: 'Someone just posted a ${newItem.type} item that matches your ${myItem.type} "${myItem.name}"!',
                );
                break;
              }
            }
          }
        }
      } else {
        merged[remoteId] = ItemModel.fromJson(remote);
      }
    }
    items.value = merged.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    _saveLocal();
  }

  void _saveLocal() {
    _storage.write('items', items.map((e) => e.toJson()).toList());
  }

  // ── Add item: upload image → save locally → push to Supabase ──
  Future<void> addItem({
    required String name,
    required String type,
    required String category,
    required String location,
    String? liveLocation,
    required String description,
    required String imagePath,
    required String postedByEmail,
    required String postedByName,
    required String postedByReg,
    required String postedByBranch,
  }) async {
    // Upload image to Supabase Storage
    String finalImagePath = imagePath;
    if (imagePath.isNotEmpty && !imagePath.startsWith('http')) {
      final uploaded =
          await SupabaseService.uploadImage(File(imagePath), 'items');
      if (uploaded != null) finalImagePath = uploaded;
    }

    final newItem = ItemModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      type: type,
      category: category,
      location: location,
      liveLocation: liveLocation,
      description: description,
      imagePath: finalImagePath,
      timestamp: DateTime.now(),
      postedByEmail: postedByEmail,
      postedByName: postedByName,
      postedByReg: postedByReg,
      postedByBranch: postedByBranch,
      status: 'open',
    );
    items.insert(0, newItem);
    _saveLocal();
    await SupabaseService.upsertItem(newItem.toJson());
  }

  Future<void> claimItem(
    String itemId,
    String claimerEmail, {
    String? regNumber,
    String? idCardUrl,
  }) async {
    final idx = items.indexWhere((i) => i.id == itemId);
    if (idx == -1) return;
    items[idx].status = 'claimed';
    items[idx].claimedByEmail = claimerEmail;
    items[idx].claimRegNumber = regNumber;
    items[idx].claimIdCardUrl = idCardUrl;
    items.refresh();
    _saveLocal();
    await SupabaseService.upsertItem(items[idx].toJson());
  }

  Future<void> acceptClaim(String itemId, {String? handoverPhotoPath}) async {
    final idx = items.indexWhere((i) => i.id == itemId);
    if (idx == -1) return;

    String? handoverUrl;
    if (handoverPhotoPath != null && handoverPhotoPath.isNotEmpty) {
      handoverUrl = await SupabaseService.uploadImage(
          File(handoverPhotoPath), 'handover');
    }

    items[idx].status = 'resolved';
    items[idx].handoverPhotoUrl = handoverUrl;
    items.refresh();
    _saveLocal();
    await SupabaseService.upsertItem(items[idx].toJson());

    // Award +50 Karma to the hero!
    // If it was a Found item, the poster is the hero. If it was a Lost item, the claimer is the hero.
    final heroEmail = items[idx].type == 'Found' 
        ? items[idx].postedByEmail 
        : (items[idx].claimedByEmail ?? '');
    if (heroEmail.isNotEmpty) {
      await SupabaseService.addKarma(heroEmail, 50);
    }
  }

  Future<void> rejectClaim(String itemId) async {
    final idx = items.indexWhere((i) => i.id == itemId);
    if (idx == -1) return;
    items[idx].status = 'open';
    items[idx].claimedByEmail = null;
    items[idx].claimRegNumber = null;
    items[idx].claimIdCardUrl = null;
    items.refresh();
    _saveLocal();
    await SupabaseService.upsertItem(items[idx].toJson());
  }

  Future<void> removeItem(String itemId) async {
    items.removeWhere((i) => i.id == itemId);
    _saveLocal();
    try {
      await SupabaseService.client
          .from('items')
          .update({'status': 'removed'}).eq('id', itemId);
    } catch (_) {}
  }
}
