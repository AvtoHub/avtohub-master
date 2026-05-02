import 'package:cloud_firestore/cloud_firestore.dart';

enum OfferStatus {
  pending('pending', 'Ожидает'),
  accepted('accepted', 'Принято'),
  rejected('rejected', 'Отклонено');

  const OfferStatus(this.value, this.label);
  final String value;
  final String label;

  static OfferStatus fromValue(String value) {
    return OfferStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => OfferStatus.pending,
    );
  }
}

class ProviderOffer {
  final String id;
  final String requestId;
  final String providerId;
  final String providerName;
  final String providerPhone;
  final double estimatedPrice;
  final int estimatedArrivalMinutes;
  final String message;
  final OfferStatus status;
  final DateTime createdAt;

  const ProviderOffer({
    required this.id,
    required this.requestId,
    required this.providerId,
    required this.providerName,
    required this.providerPhone,
    required this.estimatedPrice,
    required this.estimatedArrivalMinutes,
    required this.message,
    required this.status,
    required this.createdAt,
  });

  factory ProviderOffer.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProviderOffer(
      id: doc.id,
      requestId: data['requestId'] as String? ?? '',
      providerId: data['providerId'] as String? ?? '',
      providerName: data['providerName'] as String? ?? '',
      providerPhone: data['providerPhone'] as String? ?? '',
      estimatedPrice: (data['estimatedPrice'] as num?)?.toDouble() ?? 0,
      estimatedArrivalMinutes: data['estimatedArrivalMinutes'] as int? ?? 0,
      message: data['message'] as String? ?? '',
      status: OfferStatus.fromValue(data['status'] as String? ?? 'pending'),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'requestId': requestId,
        'providerId': providerId,
        'providerName': providerName,
        'providerPhone': providerPhone,
        'estimatedPrice': estimatedPrice,
        'estimatedArrivalMinutes': estimatedArrivalMinutes,
        'message': message,
        'status': status.value,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  ProviderOffer copyWith({
    String? id,
    String? requestId,
    String? providerId,
    String? providerName,
    String? providerPhone,
    double? estimatedPrice,
    int? estimatedArrivalMinutes,
    String? message,
    OfferStatus? status,
    DateTime? createdAt,
  }) {
    return ProviderOffer(
      id: id ?? this.id,
      requestId: requestId ?? this.requestId,
      providerId: providerId ?? this.providerId,
      providerName: providerName ?? this.providerName,
      providerPhone: providerPhone ?? this.providerPhone,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      estimatedArrivalMinutes:
          estimatedArrivalMinutes ?? this.estimatedArrivalMinutes,
      message: message ?? this.message,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
