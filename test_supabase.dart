import 'package:supabase/supabase.dart';

import 'package:reclaim_it/models/item_model.dart';

Future<void> main() async {
  final client = SupabaseClient(
    'https://rccfdbaivejlmowugiwx.supabase.co',
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJjY2ZkYmFpdmVqbG1vd3VnaXd4Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzkzMDY3NzcsImV4cCI6MjA5NDg4Mjc3N30.c69jv4lO8XEy3i6ft0ginJBhg3ADAmcVPwolU5ZpzZ0',
  );

  print('Testing items table insert...');
  try {
    final item = ItemModel(
      id: 'test_id_full',
      name: 'Full Name Test',
      type: 'Lost',
      category: 'Electronics',
      location: 'test',
      description: 'test',
      imagePath: '',
      timestamp: DateTime.now(),
      postedByEmail: 'test@test.com',
      postedByName: 'Test Name',
      postedByReg: '12345',
      postedByBranch: 'CSE',
    );
    await client.from('items').upsert(item.toJson());
    print('✅ items insert SUCCESS');
    
    print('Testing items table select...');
    final response = await client.from('items').select().limit(5);
    print('✅ items select SUCCESS: ${response.length} items found');
  } catch (e) {
    print('❌ items test FAILED: $e');
  }

  print('Testing notifications table insert...');
  try {
    await client.from('notifications').insert({
      'id': '123e4567-e89b-12d3-a456-426614174000',
      'userEmail': 'test@test.com',
      'title': 'test',
      'body': 'test',
      'isRead': false,
      'timestamp': DateTime.now().toIso8601String(),
    });
    print('✅ notifications insert SUCCESS');
  } catch (e) {
    print('❌ notifications test FAILED: $e');
  }
}
