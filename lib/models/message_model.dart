class MessageModel {
  String id;
  String itemId;        // The item this chat belongs to
  String senderEmail;
  String receiverEmail;
  String text;
  DateTime timestamp;

  MessageModel({
    required this.id,
    required this.itemId,
    required this.senderEmail,
    required this.receiverEmail,
    required this.text,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'item_id': itemId,         // Supabase column name
        'sender_email': senderEmail,
        'receiver_email': receiverEmail,
        'text': text,
        'timestamp': timestamp.toIso8601String(),
      };

  // Supports both Supabase snake_case and legacy camelCase
  factory MessageModel.fromJson(Map<String, dynamic> json) => MessageModel(
        id: json['id'],
        itemId: json['item_id'] ?? json['itemId'] ?? '',
        senderEmail: json['sender_email'] ?? json['senderEmail'] ?? '',
        receiverEmail: json['receiver_email'] ?? json['receiverEmail'] ?? '',
        text: json['text'],
        timestamp: DateTime.parse(json['timestamp']),
      );
}
