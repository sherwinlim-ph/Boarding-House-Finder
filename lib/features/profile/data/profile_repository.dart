import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:boarding_house_finder/core/utils/firebase_bootstrap.dart';
import 'package:boarding_house_finder/features/profile/models/student_profile.dart';

/// Persists student profile updates and preferences in Cloud Firestore.
class ProfileRepository {
  FirebaseFirestore? get _firestore =>
      FirebaseBootstrap.isReady ? FirebaseFirestore.instance : null;

  Future<StudentProfile?> getProfile(String uid) async {
    final db = _firestore;
    if (db == null || uid.isEmpty) return null;
    final doc = await db.collection('students').doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return StudentProfile.fromMap(doc.data()!, uid: uid);
  }

  Future<void> updateProfile(StudentProfile profile) async {
    final db = _firestore;
    if (db == null || profile.uid.isEmpty) {
      throw StateError(
        FirebaseBootstrap.errorMessage ??
            'Firebase is not connected yet. Unable to save profile.',
      );
    }
    await db
        .collection('students')
        .doc(profile.uid)
        .set(profile.toMap(), SetOptions(merge: true));
  }
}
