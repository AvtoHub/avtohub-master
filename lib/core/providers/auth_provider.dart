import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/provider_model.dart';
import '../services/location_service.dart';

// ── Firebase Auth state ─────────────────────────────────
final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

// ── Provider profile (Firestore) ────────────────────────
final providerProfileProvider = StreamProvider<ProviderModel?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return const Stream.empty();
      return FirebaseFirestore.instance
          .collection('providers')
          .doc(user.uid)
          .snapshots()
          .map((doc) {
        if (!doc.exists) return null;
        return ProviderModel.fromFirestore(doc);
      });
    },
    loading: () => const Stream.empty(),
    error: (_, __) => const Stream.empty(),
  );
});

// ── Auth service ────────────────────────────────────────
class AuthService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthService(this._auth, this._firestore);

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
  }) async {
    return _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<UserCredential?> signInWithGoogle() async {
    final googleUser = await GoogleSignIn().signIn();
    if (googleUser == null) return null;
    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    return _auth.signInWithCredential(credential);
  }

  Future<void> signOut() async {
    LocationService().stopTracking();
    await GoogleSignIn().signOut();
    await _auth.signOut();
  }

  Future<bool> isProviderRegistered(String uid) async {
    final doc = await _firestore.collection('providers').doc(uid).get();
    return doc.exists;
  }

  Future<void> createProviderProfile({
    required String uid,
    required String name,
    required String phone,
    required List<ServiceType> serviceTypes,
    VehicleInfo? vehicleInfo,
    String? photoUrl,
  }) async {
    final provider = ProviderModel(
      id: uid,
      userId: uid,
      name: name,
      phone: phone,
      photoUrl: photoUrl,
      rating: 0.0,
      reviewCount: 0,
      isOnline: false,
      serviceTypes: serviceTypes,
      vehicleInfo: vehicleInfo,
      documents: [],
      isVerified: false,
      createdAt: DateTime.now(),
      totalEarnings: 0.0,
      completedJobs: 0,
    );
    await _firestore
        .collection('providers')
        .doc(uid)
        .set(provider.toFirestore());
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }
}

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(
    FirebaseAuth.instance,
    FirebaseFirestore.instance,
  );
});
