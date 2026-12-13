import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Initializes Firebase safely without crashing when google-services.json
/// has not yet been linked for local builds or unit tests.
class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool _isReady = false;
  static String? _errorMessage;

  static bool get isReady => _isReady;
  static String? get errorMessage => _errorMessage;

  static Future<bool> initialize() async {
    if (_isReady) return true;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _isReady = true;
      _errorMessage = null;
      return true;
    } catch (e) {
      _isReady = false;
      _errorMessage =
          'Firebase is not linked yet. Add android/app/google-services.json to enable live student accounts and Firestore sync.';
      debugPrint('FirebaseBootstrap: $e');
      return false;
    }
  }
}
