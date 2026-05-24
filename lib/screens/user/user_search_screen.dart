import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../services/supabase_service.dart';

class UserSearchScreen extends StatefulWidget {
  const UserSearchScreen({Key? key}) : super(key: key);

  @override
  State<UserSearchScreen> createState() => _UserSearchScreenState();
}

class _UserSearchScreenState extends State<UserSearchScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _results = [];
  bool _isLoading = false;

  Future<void> _search() async {
    final query = _searchCtrl.text.trim();
    if (query.isEmpty) {
      setState(() => _results = []);
      return;
    }
    setState(() => _isLoading = true);
    final res = await SupabaseService.searchUsers(query);
    // Don't show myself
    final myEmail = Get.find<AuthController>().currentUserEmail;
    res.removeWhere((u) => u['email'] == myEmail);
    setState(() {
      _results = res;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Users'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Search by Name or Reg Number',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchCtrl.clear();
                    _search();
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                filled: true,
                fillColor: Colors.grey[200],
              ),
              onSubmitted: (_) => _search(),
              onChanged: (_) => _search(),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _results.isEmpty
                    ? const Center(child: Text('No users found.'))
                    : ListView.builder(
                        itemCount: _results.length,
                        itemBuilder: (context, index) {
                          final user = _results[index];
                          final email = user['email'] as String;
                          final name = user['name'] ?? 'Unknown';
                          final reg = user['reg_number'] ?? '';
                          final pic = user['profile_picture_url'] ?? '';

                          return Obx(() {
                            final isOnline = auth.onlineUserEmails.contains(email);
                            return ListTile(
                              leading: Stack(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: Colors.indigo.withValues(alpha: 0.2),
                                    backgroundImage: pic.isNotEmpty ? NetworkImage(pic) : null,
                                    child: pic.isEmpty ? const Icon(Icons.person, color: Colors.indigo) : null,
                                  ),
                                  if (isOnline)
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: Container(
                                        width: 12,
                                        height: 12,
                                        decoration: BoxDecoration(
                                          color: Colors.green,
                                          shape: BoxShape.circle,
                                          border: Border.all(color: Colors.white, width: 2),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text(reg.isNotEmpty ? 'Reg: $reg' : email),
                              trailing: ElevatedButton.icon(
                                icon: const Icon(Icons.person_add, size: 16),
                                label: const Text('Add'),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                                  textStyle: const TextStyle(fontSize: 12),
                                ),
                                onPressed: () async {
                                  await SupabaseService.sendFriendRequest(auth.currentUserEmail, email);
                                  Get.snackbar('Sent', 'Friend request sent to $name!', snackPosition: SnackPosition.BOTTOM);
                                },
                              ),
                            );
                          });
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
