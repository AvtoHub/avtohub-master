import 'package:cloud_firestore/cloud_firestore.dart';

// Режим работы мастера
enum WorkMode {
  mobile('mobile', 'Выезд к клиенту'),
  stationary('stationary', 'Приём на СТО / мастерской'),
  both('both', 'Выезд + приём на месте');

  const WorkMode(this.value, this.label);
  final String value;
  final String label;

  static WorkMode fromValue(String value) {
    return WorkMode.values.firstWhere(
      (e) => e.value == value,
      orElse: () => WorkMode.mobile,
    );
  }
}

enum ServiceType {
  // — Выездные услуги —
  towTruck('tow_truck', 'Эвакуатор'),
  tireChange('tire_change', 'Шиномонтаж'),
  batteryCharge('battery_charge', 'Зарядка АКБ'),
  fuelDelivery('fuel_delivery', 'Доставка топлива'),
  emergencyRepair('emergency_repair', 'Выездной ремонт'),
  // — Мастер по вызову / СТО —
  carDiagnostics('car_diagnostics', 'Диагностика'),
  electricalRepair('electrical_repair', 'Электрика авто'),
  suspensionRepair('suspension_repair', 'Подвеска и ходовая'),
  bodyWork('body_work', 'Кузовной ремонт'),
  oilChange('oil_change', 'Замена масла и жидкостей');

  const ServiceType(this.value, this.label);
  final String value;
  final String label;

  static ServiceType fromValue(String value) {
    return ServiceType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => ServiceType.emergencyRepair,
    );
  }
}

class ProviderLocation {
  final double lat;
  final double lng;

  const ProviderLocation({required this.lat, required this.lng});

  factory ProviderLocation.fromMap(Map<String, dynamic> map) {
    return ProviderLocation(
      lat: (map['lat'] as num).toDouble(),
      lng: (map['lng'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() => {'lat': lat, 'lng': lng};

  ProviderLocation copyWith({double? lat, double? lng}) {
    return ProviderLocation(lat: lat ?? this.lat, lng: lng ?? this.lng);
  }
}

class VehicleInfo {
  final String make;
  final String model;
  final String year;
  final String plateNumber;

  const VehicleInfo({
    required this.make,
    required this.model,
    required this.year,
    required this.plateNumber,
  });

  factory VehicleInfo.fromMap(Map<String, dynamic> map) {
    return VehicleInfo(
      make: map['make'] as String? ?? '',
      model: map['model'] as String? ?? '',
      year: map['year'] as String? ?? '',
      plateNumber: map['plateNumber'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'make': make,
        'model': model,
        'year': year,
        'plateNumber': plateNumber,
      };

  VehicleInfo copyWith({
    String? make,
    String? model,
    String? year,
    String? plateNumber,
  }) {
    return VehicleInfo(
      make: make ?? this.make,
      model: model ?? this.model,
      year: year ?? this.year,
      plateNumber: plateNumber ?? this.plateNumber,
    );
  }
}

class WorkSchedule {
  final List<int> workDays; // 1=Mon ... 7=Sun
  final String startTime; // "09:00"
  final String endTime;   // "18:00"

  const WorkSchedule({
    required this.workDays,
    required this.startTime,
    required this.endTime,
  });

  factory WorkSchedule.fromMap(Map<String, dynamic> map) {
    return WorkSchedule(
      workDays: List<int>.from(map['workDays'] as List? ?? [1, 2, 3, 4, 5]),
      startTime: map['startTime'] as String? ?? '08:00',
      endTime: map['endTime'] as String? ?? '20:00',
    );
  }

  Map<String, dynamic> toMap() => {
        'workDays': workDays,
        'startTime': startTime,
        'endTime': endTime,
      };

  WorkSchedule copyWith({
    List<int>? workDays,
    String? startTime,
    String? endTime,
  }) {
    return WorkSchedule(
      workDays: workDays ?? this.workDays,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
    );
  }
}

class ProviderModel {
  final String id;
  final String userId;
  final String name;
  final String phone;
  final String? photoUrl;
  final double rating;
  final int reviewCount;
  final bool isOnline;
  final ProviderLocation? currentLocation;
  final List<ServiceType> serviceTypes;
  final VehicleInfo? vehicleInfo;
  final List<String> documents;
  final bool isVerified;
  final DateTime createdAt;
  final double totalEarnings;
  final int completedJobs;
  final String? description;
  final WorkSchedule? workSchedule;
  final double workRadius; // km
  final String? bankCard;
  final String? bankPhone;
  final WorkMode workMode;
  final String? stationAddress; // адрес СТО / мастерской
  final bool isOnVacation;

  const ProviderModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.phone,
    this.photoUrl,
    required this.rating,
    required this.reviewCount,
    required this.isOnline,
    this.currentLocation,
    required this.serviceTypes,
    this.vehicleInfo,
    required this.documents,
    required this.isVerified,
    required this.createdAt,
    required this.totalEarnings,
    required this.completedJobs,
    this.description,
    this.workSchedule,
    this.workRadius = 15.0,
    this.bankCard,
    this.bankPhone,
    this.workMode = WorkMode.mobile,
    this.stationAddress,
    this.isOnVacation = false,
  });

  factory ProviderModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProviderModel(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      name: data['name'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: data['reviewCount'] as int? ?? 0,
      isOnline: data['isOnline'] as bool? ?? false,
      currentLocation: data['currentLocation'] != null
          ? ProviderLocation.fromMap(
              data['currentLocation'] as Map<String, dynamic>)
          : null,
      serviceTypes: (data['serviceTypes'] as List<dynamic>?)
              ?.map((e) => ServiceType.fromValue(e as String))
              .toList() ??
          [],
      vehicleInfo: data['vehicleInfo'] != null
          ? VehicleInfo.fromMap(data['vehicleInfo'] as Map<String, dynamic>)
          : null,
      documents:
          List<String>.from(data['documents'] as List<dynamic>? ?? []),
      isVerified: data['isVerified'] as bool? ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      totalEarnings: (data['totalEarnings'] as num?)?.toDouble() ?? 0.0,
      completedJobs: data['completedJobs'] as int? ?? 0,
      description: data['description'] as String?,
      workSchedule: data['workSchedule'] != null
          ? WorkSchedule.fromMap(
              data['workSchedule'] as Map<String, dynamic>)
          : null,
      workRadius: (data['workRadius'] as num?)?.toDouble() ?? 15.0,
      bankCard: data['bankCard'] as String?,
      bankPhone: data['bankPhone'] as String?,
      workMode: WorkMode.fromValue(data['workMode'] as String? ?? 'mobile'),
      stationAddress: data['stationAddress'] as String?,
      isOnVacation: data['isOnVacation'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'userId': userId,
        'name': name,
        'phone': phone,
        'photoUrl': photoUrl,
        'rating': rating,
        'reviewCount': reviewCount,
        'isOnline': isOnline,
        'currentLocation': currentLocation?.toMap(),
        'serviceTypes': serviceTypes.map((e) => e.value).toList(),
        'vehicleInfo': vehicleInfo?.toMap(),
        'documents': documents,
        'isVerified': isVerified,
        'createdAt': Timestamp.fromDate(createdAt),
        'totalEarnings': totalEarnings,
        'completedJobs': completedJobs,
        'description': description,
        'workSchedule': workSchedule?.toMap(),
        'workRadius': workRadius,
        'bankCard': bankCard,
        'bankPhone': bankPhone,
        'workMode': workMode.value,
        'stationAddress': stationAddress,
        'isOnVacation': isOnVacation,
      };

  ProviderModel copyWith({
    String? id,
    String? userId,
    String? name,
    String? phone,
    String? photoUrl,
    double? rating,
    int? reviewCount,
    bool? isOnline,
    ProviderLocation? currentLocation,
    List<ServiceType>? serviceTypes,
    VehicleInfo? vehicleInfo,
    List<String>? documents,
    bool? isVerified,
    DateTime? createdAt,
    double? totalEarnings,
    int? completedJobs,
    String? description,
    WorkSchedule? workSchedule,
    double? workRadius,
    String? bankCard,
    String? bankPhone,
    WorkMode? workMode,
    String? stationAddress,
    bool? isOnVacation,
  }) {
    return ProviderModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      photoUrl: photoUrl ?? this.photoUrl,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isOnline: isOnline ?? this.isOnline,
      currentLocation: currentLocation ?? this.currentLocation,
      serviceTypes: serviceTypes ?? this.serviceTypes,
      vehicleInfo: vehicleInfo ?? this.vehicleInfo,
      documents: documents ?? this.documents,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
      totalEarnings: totalEarnings ?? this.totalEarnings,
      completedJobs: completedJobs ?? this.completedJobs,
      description: description ?? this.description,
      workSchedule: workSchedule ?? this.workSchedule,
      workRadius: workRadius ?? this.workRadius,
      bankCard: bankCard ?? this.bankCard,
      bankPhone: bankPhone ?? this.bankPhone,
      workMode: workMode ?? this.workMode,
      stationAddress: stationAddress ?? this.stationAddress,
      isOnVacation: isOnVacation ?? this.isOnVacation,
    );
  }
}
