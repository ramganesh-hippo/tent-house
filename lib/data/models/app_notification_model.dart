// lib/data/models/app_notification_model.dart

class AppNotificationModel {
  final String id;
  final String title;
  final String body;
  final String type; // 'booking_request' | 'booking_confirmed' | 'booking_cancelled' | 'booking_completed'
  final String bookingId;
  final bool isRead;
  final DateTime createdAt;

  const AppNotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.bookingId,
    this.isRead = false,
    required this.createdAt,
  });

  factory AppNotificationModel.fromMap(Map<String, dynamic> map, String id) =>
      AppNotificationModel(
        id: id,
        title: map['title'] ?? '',
        body: map['body'] ?? '',
        type: map['type'] ?? '',
        bookingId: map['bookingId'] ?? '',
        isRead: map['isRead'] ?? false,
        createdAt: DateTime.fromMillisecondsSinceEpoch(
            (map['createdAt'] as int?) ?? 0),
      );

  Map<String, dynamic> toMap() => {
        'title': title,
        'body': body,
        'type': type,
        'bookingId': bookingId,
        'isRead': isRead,
        'createdAt': createdAt.millisecondsSinceEpoch,
      };
}
