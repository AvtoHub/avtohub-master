import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/assistance_request_model.dart';
import '../../../core/models/provider_model.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/services/location_service.dart';

// Incoming requests stream (filtered by distance ~15km)
final incomingRequestsProvider =
    StreamProvider<List<AssistanceRequest>>((ref) {
  final profile = ref.watch(providerProfileProvider).valueOrNull;
  if (profile == null || !profile.isOnline) return const Stream.empty();

  final location = profile.currentLocation;
  if (location == null) return const Stream.empty();

  return FirebaseFirestore.instance
      .collection('service_requests')
      .where('status', isEqualTo: 'offersCollecting')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) {
    final requests = snap.docs
        .map(AssistanceRequest.fromFirestore)
        .where((req) {
      // Client-side geo filter
      final distance = LocationService.distanceBetween(
        location.lat,
        location.lng,
        req.location.lat,
        req.location.lng,
      );
      // Also filter by provider's service types
      final supportsService =
          profile.serviceTypes.contains(req.serviceType);
      return distance <= profile.workRadius && supportsService;
    }).toList();
    return requests;
  });
});

// Offer sending state
class OfferState {
  final bool isLoading;
  final String? error;
  final bool isSubmitted;

  const OfferState({
    this.isLoading = false,
    this.error,
    this.isSubmitted = false,
  });

  OfferState copyWith({
    bool? isLoading,
    String? error,
    bool? isSubmitted,
  }) {
    return OfferState(
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      isSubmitted: isSubmitted ?? this.isSubmitted,
    );
  }
}

class OfferNotifier extends StateNotifier<OfferState> {
  OfferNotifier() : super(const OfferState());

  Future<void> sendOffer({
    required AssistanceRequest request,
    required ProviderModel provider,
    required double estimatedPrice,
    required int estimatedArrivalMinutes,
    required String message,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final offerData = {
        'requestId': request.id,
        'providerId': provider.id,
        'providerName': provider.name,
        'providerPhone': provider.phone,
        'providerPhotoURL': provider.photoUrl,
        'providerRating': provider.rating,
        'providerReviewCount': provider.reviewCount,
        'estimatedPrice': estimatedPrice,
        'estimatedArrivalMinutes': estimatedArrivalMinutes,
        'message': message,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      final batch = FirebaseFirestore.instance.batch();
      final offerRef = FirebaseFirestore.instance
          .collection('service_requests')
          .doc(request.id)
          .collection('offers')
          .doc();
      batch.set(offerRef, offerData);
      batch.update(
        FirebaseFirestore.instance.collection('service_requests').doc(request.id),
        {'offersCount': FieldValue.increment(1)},
      );
      await batch.commit();

      state = state.copyWith(isLoading: false, isSubmitted: true);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void reset() {
    state = const OfferState();
  }
}

final offerNotifierProvider =
    StateNotifierProvider.autoDispose<OfferNotifier, OfferState>(
  (ref) => OfferNotifier(),
);
