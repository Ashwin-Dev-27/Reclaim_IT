import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/supabase_service.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({Key? key}) : super(key: key);

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  List<UserModel> _topUsers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLeaderboard();
  }

  Future<void> _loadLeaderboard() async {
    setState(() => _isLoading = true);
    final users = await SupabaseService.getTopUsers();
    setState(() {
      _topUsers = users;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Karma Leaderboard 🏆'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadLeaderboard,
              child: _topUsers.isEmpty
                  ? const Center(child: Text('No karma points yet!'))
                  : ListView.builder(
                      itemCount: _topUsers.length,
                      itemBuilder: (context, index) {
                        final user = _topUsers[index];
                        final isTop3 = index < 3;
                        
                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          elevation: isTop3 ? 4 : 1,
                          color: index == 0 ? Colors.amber.shade100 : Colors.white,
                          child: ListTile(
                            leading: Stack(
                              alignment: Alignment.center,
                              children: [
                                CircleAvatar(
                                  backgroundColor: isTop3 ? Colors.amber : Colors.indigo,
                                  child: Text('${index + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                            title: Text(
                              user.name.isNotEmpty ? user.name : 'Unknown User',
                              style: TextStyle(fontWeight: isTop3 ? FontWeight.bold : FontWeight.normal),
                            ),
                            subtitle: Text('${user.branch} • Batch ${user.batchYear}'),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('${user.karmaPoints}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.amber)),
                                const Text('Karma', style: TextStyle(fontSize: 10, color: Colors.grey)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
