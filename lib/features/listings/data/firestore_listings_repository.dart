import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:boarding_house_finder/core/utils/firebase_bootstrap.dart';
import 'package:boarding_house_finder/features/listings/models/boarding_house.dart';

/// Reads and writes boarding house rental metadata in Cloud Firestore
/// (`boarding_houses/{id}`) to enrich live Google Places results or store
/// student-submitted boarding houses across the Philippines.
class FirestoreListingsRepository {
  FirebaseFirestore? get _firestore =>
      FirebaseBootstrap.isReady ? FirebaseFirestore.instance : null;

  Future<List<BoardingHouse>> fetchListings() async {
    final db = _firestore;
    if (db == null) return const [];
    final snapshot = await db
        .collection('boarding_houses')
        .limit(100)
        .get();
    return snapshot.docs
        .map((doc) => BoardingHouse.fromMap(doc.data(), id: doc.id))
        .toList();
  }

  Future<Map<String, BoardingHouse>> fetchListingsById() async {
    final items = await fetchListings();
    return {for (final item in items) item.id: item};
  }

  Future<void> saveListing(BoardingHouse listing) async {
    final db = _firestore;
    if (db == null) {
      throw StateError(
        FirebaseBootstrap.errorMessage ??
            'Firebase is not connected yet. Link your Firebase project first.',
      );
    }
    await db
        .collection('boarding_houses')
        .doc(listing.id)
        .set(listing.toMap(), SetOptions(merge: true));
  }
}
