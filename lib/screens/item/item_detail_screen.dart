import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../models/item_model.dart';
import '../../models/user_model.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/item_controller.dart';
import '../../controllers/notification_controller.dart';
import '../../services/supabase_service.dart';
import '../chat/chat_screen.dart';

class ItemDetailScreen extends StatelessWidget {
  final ItemModel item;
  const ItemDetailScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final itemCtrl = Get.find<ItemController>();
    final notifCtrl = Get.find<NotificationController>();
    final currentEmail = auth.currentUserEmail;
    final isOwner = currentEmail == item.postedByEmail;
    final tagColor = item.type == 'Lost' ? Colors.redAccent : Colors.green;

    return Scaffold(
      appBar: AppBar(
        title: Text('${item.type} Item'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Container(
              width: double.infinity,
              height: 220,
              color: Colors.grey[200],
              child: _buildImage(item.imagePath),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Type tag
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: tagColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      item.type.toUpperCase(),
                      style: TextStyle(
                          color: tagColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.name,
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Category: ${item.category}',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const Divider(height: 24),
                  _infoRow(Icons.location_on, item.type == 'Lost' ? 'Lost At' : 'Found At', item.location),
                  const SizedBox(height: 8),
                  _infoRow(
                      Icons.calendar_today,
                      'Date',
                      DateFormat('MMMM d, y – h:mm a')
                          .format(item.timestamp)),
                  const SizedBox(height: 16),
                  // Reporter info box
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Reported By',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Color(0xFF4F46E5))),
                        const SizedBox(height: 8),
                        FutureBuilder<UserModel?>(
                          future: SupabaseService.fetchUser(item.postedByEmail),
                          builder: (context, snapshot) {
                            final profilePic = snapshot.data?.profilePictureUrl;
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: Colors.indigo.withValues(alpha: 0.1),
                                  backgroundImage: profilePic != null && profilePic.isNotEmpty
                                      ? NetworkImage(profilePic)
                                      : null,
                                  child: profilePic == null || profilePic.isEmpty
                                      ? Icon(Icons.person, color: Colors.indigo)
                                      : null,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (item.postedByName.isNotEmpty)
                                        _infoRow(Icons.person, 'Name', item.postedByName),
                                      if (item.postedByReg.isNotEmpty) ...[
                                        const SizedBox(height: 6),
                                        _infoRow(Icons.badge, 'Reg No', item.postedByReg),
                                      ],
                                      if (item.postedByBranch.isNotEmpty) ...[
                                        const SizedBox(height: 6),
                                        _infoRow(
                                            Icons.school, 'Branch', item.postedByBranch),
                                      ],
                                      if (item.postedByName.isEmpty) ...[
                                        const SizedBox(height: 6),
                                        _infoRow(Icons.email, 'Email', item.postedByEmail),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const Text(
                    'Description',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  Text(item.description,
                      style:
                          const TextStyle(fontSize: 15, height: 1.5)),

                  const SizedBox(height: 16),
                  if (item.liveLocation != null && item.liveLocation!.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.gps_fixed, color: Colors.blue, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('GPS Auto-Location', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blue)),
                                const SizedBox(height: 4),
                                Text(item.liveLocation!, style: const TextStyle(fontSize: 14)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 24),

                  // ── Action buttons ──
                  Obx(() {
                    final liveItem = itemCtrl.items
                        .firstWhereOrNull((i) => i.id == item.id);
                    if (liveItem == null) return const SizedBox();

                    final status = liveItem.status;

                    if (isOwner) {
                      // Owner sees claim requests
                      if (status == 'claimed') {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Claim details card
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color:
                                    Colors.orange.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                                border:
                                    Border.all(color: Colors.orange),
                              ),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${liveItem.claimedByEmail} has claimed this item.',
                                    style: const TextStyle(
                                        color: Colors.orange,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  if (liveItem.claimRegNumber != null) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                        '🎓 Reg No: ${liveItem.claimRegNumber}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w500)),
                                  ],
                                  if (liveItem.claimIdCardUrl != null) ...[
                                    const SizedBox(height: 8),
                                    const Text('ID Card:',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 6),
                                    ClipRRect(
                                      borderRadius:
                                          BorderRadius.circular(8),
                                      child: Image.network(
                                        liveItem.claimIdCardUrl!,
                                        height: 140,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            const Text(
                                                'Could not load ID card image'),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    icon: const Icon(Icons.check),
                                    label: const Text('Accept'),
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green),
                                    onPressed: () => _acceptWithHandover(
                                        context,
                                        liveItem,
                                        itemCtrl,
                                        notifCtrl),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    icon: const Icon(Icons.close),
                                    label: const Text('Reject'),
                                    onPressed: () {
                                      itemCtrl.rejectClaim(liveItem.id);
                                      notifCtrl.addNotification(
                                        userEmail:
                                            liveItem.claimedByEmail!,
                                        title: 'Claim Rejected',
                                        body:
                                            'Your claim on "${liveItem.name}" was rejected.',
                                      );
                                      Get.snackbar(
                                          'Done', 'Claim rejected.');
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.chat),
                              label: Text(
                                  'Chat with ${liveItem.claimedByEmail}'),
                              onPressed: () {
                                Get.to(() => ChatScreen(
                                      item: liveItem,
                                      otherEmail:
                                          liveItem.claimedByEmail!,
                                    ));
                              },
                            ),
                          ],
                        );
                      }
                      if (status == 'resolved') {
                        return Column(
                          children: [
                            const Center(
                              child: Text('✅ Resolved – Item returned!',
                                  style: TextStyle(
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16)),
                            ),
                            if (liveItem.handoverPhotoUrl != null) ...[
                              const SizedBox(height: 12),
                              const Text('Handover Proof:',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                    liveItem.handoverPhotoUrl!,
                                    height: 180,
                                    width: double.infinity,
                                    fit: BoxFit.cover),
                              ),
                            ],
                          ],
                        );
                      }
                      return const SizedBox();
                    } else {
                      // Non-owner
                      if (status == 'open') {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ElevatedButton.icon(
                              icon: const Icon(Icons.pan_tool),
                              label: const Text('Claim This Item'),
                              onPressed: () => _showClaimDialog(
                                  context,
                                  liveItem,
                                  currentEmail,
                                  itemCtrl,
                                  notifCtrl),
                            ),
                            const SizedBox(height: 8),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.chat),
                              label: const Text('Chat with owner'),
                              onPressed: () {
                                Get.to(() => ChatScreen(
                                      item: liveItem,
                                      otherEmail: liveItem.postedByEmail,
                                    ));
                              },
                            ),
                          ],
                        );
                      }
                      if (status == 'claimed' &&
                          liveItem.claimedByEmail == currentEmail) {
                        return Column(
                          children: [
                            const Text(
                              'You have claimed this item. Waiting for owner.',
                              style: TextStyle(color: Colors.orange),
                            ),
                            const SizedBox(height: 8),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.chat),
                              label: const Text('Chat with owner'),
                              onPressed: () {
                                Get.to(() => ChatScreen(
                                      item: liveItem,
                                      otherEmail: liveItem.postedByEmail,
                                    ));
                              },
                            ),
                          ],
                        );
                      }
                      if (status == 'resolved') {
                        return const Center(
                          child: Text(
                              '✅ This item has been returned to its owner.',
                              style: TextStyle(color: Colors.green)),
                        );
                      }
                      return const SizedBox();
                    }
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Show Claim Dialog with Reg No + ID Card ──────────────────────
  void _showClaimDialog(
      BuildContext context,
      ItemModel liveItem,
      String currentEmail,
      ItemController itemCtrl,
      NotificationController notifCtrl) {
    final storage = GetStorage();
    final savedReg = storage.read<String>('registration_number') ?? '';
    final regCtrl = TextEditingController(text: savedReg);
    File? idCardFile;
    bool isUploading = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setDlgState) {
        return AlertDialog(
          title: const Text('Claim Verification'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'To claim this item, please provide your Registration Number and a photo of the item.',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: regCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Registration Number',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.school),
                  ),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () async {
                    final picker = ImagePicker();
                    final picked = await picker.pickImage(
                        source: ImageSource.gallery, imageQuality: 80);
                    if (picked != null) {
                      setDlgState(() => idCardFile = File(picked.path));
                    }
                  },
                  child: Container(
                    height: 110,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: idCardFile != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(idCardFile!,
                                fit: BoxFit.cover, width: double.infinity))
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.image_outlined,
                                  size: 36, color: Colors.grey),
                              SizedBox(height: 6),
                              Text('Tap to upload item photo',
                                  style: TextStyle(color: Colors.grey)),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: isUploading
                  ? null
                  : () async {
                      final finalReg = regCtrl.text.trim();
                      if (finalReg.isEmpty) {
                        Get.snackbar('Required',
                            'Please enter your registration number');
                        return;
                      }

                      final authCtrl = Get.find<AuthController>();
                      if (finalReg != authCtrl.userProfile.value.regNumber) {
                        Get.snackbar(
                          'Verification Failed',
                          'This registration number does not match your account profile.',
                          backgroundColor: Colors.red,
                          colorText: Colors.white,
                        );
                        return;
                      }

                      if (idCardFile == null) {
                        Get.snackbar(
                            'Required', 'Please upload a photo of the item');
                        return;
                      }
                      setDlgState(() => isUploading = true);
                      // Save registration number for future claims
                      storage.write('registration_number', finalReg);
                      
                      // Upload ID card to Supabase Storage
                      final idCardUrl = await SupabaseService.uploadImage(
                          idCardFile!, 'idcards');
                      setDlgState(() => isUploading = false);
                      if (ctx.mounted) Navigator.pop(ctx);
                      itemCtrl.claimItem(
                        liveItem.id,
                        currentEmail,
                        regNumber: finalReg,
                        idCardUrl: idCardUrl,
                      );
                      notifCtrl.addNotification(
                        userEmail: liveItem.postedByEmail,
                        title: 'New Claim Request',
                        body:
                            '$currentEmail claimed your "${liveItem.name}".',
                      );
                      Get.snackbar('Claimed',
                          'Claim sent! Wait for the owner to respond.');
                    },
              child: isUploading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('Submit Claim'),
            ),
          ],
        );
      }),
    );
  }

  // ── Accept Claim + Handover Photo (Camera only) ─────────────────────
  void _acceptWithHandover(
      BuildContext context,
      ItemModel liveItem,
      ItemController itemCtrl,
      NotificationController notifCtrl) {
    File? handoverFile;
    bool isUploading = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setDlgState) {
        return AlertDialog(
          title: const Text('Handover Photo'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.camera_alt, color: Colors.orange, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Take a photo of the receiver holding the item.\n'
                        'Both the person and the item must be visible.',
                        style: TextStyle(fontSize: 12, color: Colors.orange),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () async {
                  final picker = ImagePicker();
                  final picked = await picker.pickImage(
                      source: ImageSource.camera, imageQuality: 80);
                  if (picked != null) {
                    setDlgState(() => handoverFile = File(picked.path));
                  }
                },
                child: Container(
                  height: 140,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: handoverFile != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(handoverFile!,
                              fit: BoxFit.cover, width: double.infinity))
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.camera_alt,
                                size: 40, color: Colors.grey),
                            SizedBox(height: 8),
                            Text('Tap to open camera',
                                style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: isUploading
                  ? null
                  : () async {
                      if (handoverFile == null) {
                        Get.snackbar('Required',
                            'Please take a handover photo first');
                        return;
                      }
                      setDlgState(() => isUploading = true);
                      if (ctx.mounted) Navigator.pop(ctx);
                      await itemCtrl.acceptClaim(liveItem.id,
                          handoverPhotoPath: handoverFile!.path);
                      notifCtrl.addNotification(
                        userEmail: liveItem.claimedByEmail!,
                        title: 'Claim Accepted!',
                        body:
                            'Your claim on "${liveItem.name}" was accepted. Please collect the item.',
                      );
                      Get.back();
                      Get.snackbar('Done',
                          'Claim accepted. Item marked as resolved.');
                    },
              child: isUploading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('Confirm Handover'),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildImage(String imagePath) {
    if (imagePath.isEmpty) {
      return const Center(
          child: Icon(Icons.image, size: 80, color: Colors.grey));
    }
    if (imagePath.startsWith('http')) {
      return Image.network(imagePath,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              const Center(child: Icon(Icons.image, size: 80, color: Colors.grey)));
    }
    if (File(imagePath).existsSync()) {
      return Image.file(File(imagePath), fit: BoxFit.cover);
    }
    return const Center(child: Icon(Icons.image, size: 80, color: Colors.grey));
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.indigo),
        const SizedBox(width: 8),
        Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
        Expanded(child: Text(value)),
      ],
    );
  }
}
