import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boarding_house_finder/core/utils/firebase_bootstrap.dart';
import 'package:boarding_house_finder/features/listings/models/boarding_house.dart';

/// Manages saved favorite boarding houses in Cloud Firestore (when signed in)
/// with local persistence so favorites stay available offline.
class FavoritesRepository {
  static const String _localKey = 'stayfinder_saved_favorites_v1';

  FirebaseFirestore? get _firestore =>
      FirebaseBootstrap.isReady ? FirebaseFirestore.instance : null;

  Future<List<BoardingHouse>> loadFavorites({String? uid}) async {
    final db = _firestore;
    if (db != null && uid != null && uid.isNotEmpty) {
      final snapshot = await db
          .collection('students')
          .doc(uid)
          .collection('favorites')
          .orderBy('savedAt', descending: true)
          .get();
      final items = snapshot.docs
          .map((doc) => BoardingHouse.fromMap(doc.data(), id: doc.id))
          .toList();
      await _saveLocal(items);
      return items;
    }
    return _loadLocal();
  }

  Future<void> addFavorite(BoardingHouse listing, {String? uid}) async {
    final db = _firestore;
    if (db != null && uid != null && uid.isNotEmpty) {
      await db
          .collection('students')
          .doc(uid)
          .collection('favorites')
          .doc(listing.id)
          .set({
            ...listing.toMap(),
            'savedAt': FieldValue.serverTimestamp(),
          });
    }
    final current = await _loadLocal();
    final updated = [
      listing,
      ...current.where((item) => item.id != listing.id),
    ];
    await _saveLocal(updated);
  }

  Future<void> removeFavorite(String listingId, {String? uid}) async {
    final db = _firestore;
    if (db != null && uid != null && uid.isNotEmpty) {
      await db
          .collection('students')
          .doc(uid)
          .collection('favorites')
          .doc(listingId)
          .delete();
    }
    final current = await _loadLocal();
    await _saveLocal(current.where((item) => item.id != listingId).toList());
  }

  Future<List<BoardingHouse>> _loadLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_localKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(BoardingHouse.fromMap)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> _saveLocal(List<BoardingHouse> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((e) => e.toMap()).toList());
    await prefs.setString(_localKey, encoded);
  }
}
