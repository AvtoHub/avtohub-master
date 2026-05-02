import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/assistance_request_model.dart';
import '../../../core/models/earnings_model.dart';
import '../../../core/services/location_service.dart';

// Online status provider
final isOnlineProvider = StateProvider<bool>((ref) => false);

// Toggle online/offline
final onlineToggleProvider = Provider<Future<void> Function(bool)>((ref) {
  return (bool isOnline) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    // Update local state immediately so UI reacts without waiting for Firestore
    ref.read(isOnlineProvider.notifier).state = isOnline;

    // Use set+merge so it works even if the document doesn't exist yet
    // 10s timeout to prevent hanging on slow emulator network
    await FirebaseFirestore.instance
        .collection('providers')
        .doc(uid)
        .set({'isOnline': isOnline}, SetOptions(merge: true))
        .timeout(const Duration(seconds: 10), onTimeout: () {});

    if (isOnline) {
      // Request permissions first, then start tracking
      final hasPermission =
          await LocationService().requestPermission();
      if (hasPermission) {
        LocationService().startTracking();
      }
    } else {
      LocationService().stopTracking();
    }
  };
});

// Active job (assigned to this provider)
final activeJobProvider = StreamProvider<AssistanceRequest?>((ref) {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return const Stream.empty();

  return FirebaseFirestore.instance
      .collection('service_requests')
      .where('selectedProviderId', isEqualTo: uid)
      .where('status', whereIn: [
        'selected',
        'dispatched',
        'en_route',
        'arrived',
        'in_progress',
      ])
      .snapshots()
      .map((snap) {
        if (snap.docs.isEmpty) return null;
        return AssistanceRequest.fromFirestore(snap.docs.first);
      });
});

// Recent completed jobs (last 3)
final recentJobsProvider =
    StreamProvider<List<AssistanceRequest>>((ref) {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return const Stream.empty();

  return FirebaseFirestore.instance
      .collection('service_requests')
      .where('selectedProviderId', isEqualTo: uid)
      .where('status', isEqualTo: 'completed')
      .orderBy('updatedAt', descending: true)
      .limit(3)
      .snapshots()
      .map((snap) =>
          snap.docs.map(AssistanceRequest.fromFirestore).toList());
});

// Today's earnings
final todayEarningsProvider = FutureProvider<double>((ref) async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return 0;

  final now = DateTime.now();
  final startOfDay = DateTime(now.year, now.month, now.day);

  final snap = await FirebaseFirestore.instance
      .collection('service_requests')
      .where('selectedProviderId', isEqualTo: uid)
      .where('status', isEqualTo: 'completed')
      .where('updatedAt',
          isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
      .get();

  double total = 0;
  for (final doc in snap.docs) {
    final req = AssistanceRequest.fromFirestore(doc);
    total += req.estimatedPrice ?? 0;
  }
  // Apply 15% commission
  return total * kProviderRate;
});

// Month earnings
final monthEarningsProvider = FutureProvider<double>((ref) async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return 0;

  final now = DateTime.now();
  final startOfMonth = DateTime(now.year, now.month, 1);

  final snap = await FirebaseFirestore.instance
      .collection('service_requests')
      .where('selectedProviderId', isEqualTo: uid)
      .where('status', isEqualTo: 'completed')
      .where('updatedAt',
          isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
      .get();

  double total = 0;
  for (final doc in snap.docs) {
    final req = AssistanceRequest.fromFirestore(doc);
    total += req.estimatedPrice ?? 0;
  }
  return total * kProviderRate;
});
