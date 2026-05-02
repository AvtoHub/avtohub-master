import 'package:cloud_firestore/cloud_firestore.dart';
import 'provider_model.dart';

enum RequestStatus {
  offersCollecting('offersCollecting', 'Поиск мастера'),
  selected('selected', 'Принято'),
  dispatched('dispatched', 'Мастер едет'),
  enRoute('en_route', 'В пути'),
  arrived('arrived', 'Прибыл'),
  inProgress('in_progress', 'Выполняется'),
  completed('completed', 'Завершено'),
  cancelled('cancelled', 'Отменено');

  const RequestStatus(this.value, this.label);
  final String value;
  final String label;

  static RequestStatus fromValue(String value) {
    // Backward compat with legacy status names
    if (value == 'searching') return RequestStatus.offersCollecting;
    if (value == 'accepted') return RequestStatus.selected;
    return RequestStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => RequestStatus.offersCollecting,
    );
  }

  bool get isActive => [
        RequestStatus.selected,
        RequestStatus.dispatched,
        RequestStatus.enRoute,
        RequestStatus.arrived,
        RequestStatus.inProgress,
      ].contains(this);

  bool get isFinished => [
        RequestStatus.completed,
        RequestStatus.cancelled,
      ].contains(this);
}

class RequestLocation {
  final double lat;
  final double lng;
  final String address;

  const RequestLocation({
    required this.lat,
    required this.lng,
    required this.address,
  });

  factory RequestLocation.fromMap(Map<String, dynamic> map) {
    return RequestLocation(
      lat: (map['lat'] as num).toDouble(),
      lng: (map['lng'] as num).toDouble(),
      address: map['address'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'lat': lat,
        'lng': lng,
        'address': address,
      };
}

class AssistanceRequest {
  final String id;
  final String userId;
  final ServiceType serviceType;
  final RequestStatus status;
  final RequestLocation location;
  final String description;
  final List<String> photos;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? providerId;
  final double? estimatedPrice;
  final String? chatId;
  final String? clientName;
  final String? clientPhone;
  final String? cancelReason;

  const AssistanceRequest({
    required this.id,
    required this.userId,
    required this.serviceType,
    required this.status,
    required this.location,
    required this.description,
    required this.photos,
    required this.createdAt,
    required this.updatedAt,
    this.providerId,
    this.estimatedPrice,
    this.chatId,
    this.clientName,
    this.clientPhone,
    this.cancelReason,
  });

  factory AssistanceRequest.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AssistanceRequest(
      id: doc.id,
      userId: data['clientId'] as String? ?? data['userId'] as String? ?? '',
      serviceType: ServiceType.fromValue(
          data['serviceType'] as String? ?? 'emergency_repair'),
      status: RequestStatus.fromValue(
          data['status'] as String? ?? 'offersCollecting'),
      location: data['location'] != null
          ? RequestLocation.fromMap(
              data['location'] as Map<String, dynamic>)
          : const RequestLocation(lat: 0, lng: 0, address: ''),
      description: data['description'] as String? ?? '',
      photos: List<String>.from(data['photos'] as List<dynamic>? ?? []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      providerId: data['selectedProviderId'] as String? ?? data['providerId'] as String?,
      estimatedPrice: (data['estimatedPrice'] as num?)?.toDouble(),
      chatId: data['chatId'] as String?,
      clientName: data['clientName'] as String?,
      clientPhone: data['clientPhone'] as String?,
      cancelReason: data['cancelReason'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'userId': userId,
        'serviceType': serviceType.value,
        'status': status.value,
        'location': location.toMap(),
        'description': description,
        'photos': photos,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
        'providerId': providerId,
        'estimatedPrice': estimatedPrice,
        'chatId': chatId,
        'clientName': clientName,
        'clientPhone': clientPhone,
        'cancelReason': cancelReason,
      };

  AssistanceRequest copyWith({
    String? id,
    String? userId,
    ServiceType? serviceType,
    RequestStatus? status,
    RequestLocation? location,
    String? description,
    List<String>? photos,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? providerId,
    double? estimatedPrice,
    String? chatId,
    String? clientName,
    String? clientPhone,
    String? cancelReason,
  }) {
    return AssistanceRequest(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      serviceType: serviceType ?? this.serviceType,
      status: status ?? this.status,
      location: location ?? this.location,
      description: description ?? this.description,
      photos: photos ?? this.photos,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      providerId: providerId ?? this.providerId,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      chatId: chatId ?? this.chatId,
      clientName: clientName ?? this.clientName,
      clientPhone: clientPhone ?? this.clientPhone,
      cancelReason: cancelReason ?? this.cancelReason,
    );
  }
}
