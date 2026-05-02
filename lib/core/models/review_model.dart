import 'package:cloud_firestore/cloud_firestore.dart';

class ReviewModel {
  final String id;
  final String providerId;
  final String clientId;
  final String clientName;
  final String? clientPhotoUrl;
  final double rating;
  final String comment;
  final String? serviceType;
  final DateTime createdAt;

  const ReviewModel({
    required this.id,
    required this.providerId,
    required this.clientId,
    required this.clientName,
    this.clientPhotoUrl,
    required this.rating,
    required this.comment,
    this.serviceType,
    required this.createdAt,
  });

  factory ReviewModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ReviewModel(
      id: doc.id,
      providerId: data['providerId'] as String? ?? '',
      clientId: data['userId'] as String? ?? data['clientId'] as String? ?? '',
      clientName: data['userName'] as String? ?? data['clientName'] as String? ?? 'Клиент',
      clientPhotoUrl: data['userPhotoUrl'] as String?,
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      comment: data['comment'] as String? ?? '',
      serviceType: data['serviceType'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
