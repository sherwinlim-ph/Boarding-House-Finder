import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:boarding_house_finder/core/utils/firebase_bootstrap.dart';
import 'package:boarding_house_finder/features/profile/models/student_profile.dart';

/// Handles Firebase Authentication and initial student profile creation.
class AuthRepository {
  FirebaseAuth? get _auth =>
      FirebaseBootstrap.isReady ? FirebaseAuth.instance : null;

  FirebaseFirestore? get _firestore =>
      FirebaseBootstrap.isReady ? FirebaseFirestore.instance : null;

  User? get currentUser => _auth?.currentUser;

  Stream<User?> authStateChanges() {
    final auth = _auth;
    if (auth == null) return Stream<User?>.value(null);
    return auth.authStateChanges();
  }

  Future<StudentProfile> signIn({
    required String email,
    required String password,
  }) async {
    final auth = _requireAuth();
    final credential = await auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user!;
    return fetchOrCreateProfile(user);
  }

  Future<StudentProfile> signUp({
    required String fullName,
    required String email,
    required String password,
    required String schoolName,
  }) async {
    final auth = _requireAuth();
    final credential = await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user!;
    await user.updateDisplayName(fullName.trim());

    final profile = StudentProfile(
      uid: user.uid,
      fullName: fullName.trim(),
      email: email.trim(),
      schoolName: schoolName.trim(),
      createdAt: DateTime.now(),
    );

    final db = _firestore;
    if (db != null) {
      await db.collection('students').doc(user.uid).set(profile.toMap());
    }
    return profile;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    final auth = _requireAuth();
    await auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() async {
    await _auth?.signOut();
  }

  Future<StudentProfile> fetchOrCreateProfile(User user) async {
    final db = _firestore;
    if (db != null) {
      final doc = await db.collection('students').doc(user.uid).get();
      if (doc.exists && doc.data() != null) {
        return StudentProfile.fromMap(doc.data()!, uid: user.uid);
      }
      final fallback = StudentProfile(
        uid: user.uid,
        fullName: user.displayName?.trim().isNotEmpty == true
            ? user.displayName!.trim()
            : 'Student',
        email: user.email ?? '',
        photoUrl: user.photoURL ?? '',
        createdAt: DateTime.now(),
      );
      await db.collection('students').doc(user.uid).set(fallback.toMap());
      return fallback;
    }

    return StudentProfile(
      uid: user.uid,
      fullName: user.displayName ?? 'Student',
      email: user.email ?? '',
      photoUrl: user.photoURL ?? '',
    );
  }

  FirebaseAuth _requireAuth() {
    final auth = _auth;
    if (auth == null) {
      throw FirebaseAuthException(
        code: 'firebase-not-configured',
        message:
            FirebaseBootstrap.errorMessage ??
            'Firebase is not connected yet. Link your Firebase project first.',
      );
    }
    return auth;
  }
}
