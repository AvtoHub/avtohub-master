import 'package:cloud_firestore/cloud_firestore.dart';

enum NotificationType {
  newRequest('newRequest'),
  offerAccepted('offerAccepted'),
  chat('chat'),
  payment('payment'),
  system('system');

  const NotificationType(this.value);
  final String value;

  static NotificationType fromValue(String value) {
    return NotificationType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => NotificationType.system,
    );
  }
}

class AppNotification {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final NotificationType type;
  final bool isRead;
  final String? route;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.type,
    required this.isRead,
    this.route,
  });

  factory AppNotification.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppNotification(
      id: doc.id,
      title: data['title'] as String? ?? '',
      body: data['message'] as String? ?? data['body'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      type: NotificationType.fromValue(data['type'] as String? ?? 'system'),
      isRead: data['isRead'] as bool? ?? false,
      route: data['route'] as String?,
    );
  }
}
