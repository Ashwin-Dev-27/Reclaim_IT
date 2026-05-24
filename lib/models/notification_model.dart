class NotificationModel {
  String id;
  String userEmail;       // recipient
  String title;
  String body;
  bool isRead;
  DateTime timestamp;

  NotificationModel({
    required this.id,
    required this.userEmail,
    required this.title,
    required this.body,
    this.isRead = false,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_email': userEmail,
        'title': title,
        'body': body,
        'is_read': isRead,
        'timestamp': timestamp.toIso8601String(),
      };

  factory NotificationModel.fromJson(Map<String, dynamic> json) => NotificationModel(
        id: json['id'],
        userEmail: json['user_email'] ?? json['userEmail'] ?? '',
        title: json['title'],
        body: json['body'],
        isRead: json['is_read'] ?? json['isRead'] ?? false,
        timestamp: DateTime.parse(json['timestamp']),
      );
}
