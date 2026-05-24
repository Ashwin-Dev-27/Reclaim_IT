import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../services/supabase_service.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({Key? key}) : super(key: key);

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  List<Map<String, dynamic>> _friends = [];
  List<Map<String, dynamic>> _requests = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final myEmail = Get.find<AuthController>().currentUserEmail;
    final f = await SupabaseService.getFriends(myEmail);
    final r = await SupabaseService.getFriendRequests(myEmail);
    setState(() {
      _friends = f;
      _requests = r;
      _isLoading = false;
    });
  }

  Future<void> _acceptRequest(String id) async {
    await SupabaseService.acceptFriendRequest(id);
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Friends')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_requests.isNotEmpty) ...[
                    const Text('Friend Requests', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ..._requests.map((r) {
                      final sender = r['sender_email'];
                      return Card(
                        child: ListTile(
                          leading: const CircleAvatar(child: Icon(Icons.person)),
                          title: Text(sender),
                          trailing: ElevatedButton(
                            onPressed: () => _acceptRequest(r['id']),
                            child: const Text('Accept'),
                          ),
                        ),
                      );
                    }),
                    const Divider(height: 32),
                  ],
                  const Text('My Friends', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  if (_friends.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text('You have no friends yet. Search for users to add them!'),
                    )
                  else
                    ..._friends.map((f) {
                      final myEmail = Get.find<AuthController>().currentUserEmail;
                      final friendEmail = f['sender_email'] == myEmail ? f['receiver_email'] : f['sender_email'];
                      return Card(
                        child: ListTile(
                          leading: const CircleAvatar(child: Icon(Icons.person, color: Colors.indigo)),
                          title: Text(friendEmail),
                        ),
                      );
                    }),
                ],
              ),
            ),
    );
  }
}
