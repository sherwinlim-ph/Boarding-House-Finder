import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:boarding_house_finder/core/utils/firebase_bootstrap.dart';
import 'package:boarding_house_finder/features/auth/data/auth_repository.dart';
import 'package:boarding_house_finder/features/profile/data/profile_repository.dart';
import 'package:boarding_house_finder/features/profile/models/student_profile.dart';

/// MVVM ViewModel for student authentication and active profile state.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel({
    AuthRepository? authRepository,
    ProfileRepository? profileRepository,
  }) : _authRepository = authRepository ?? AuthRepository(),
       _profileRepository = profileRepository ?? ProfileRepository() {
    _listenToAuthState();
  }

  final AuthRepository _authRepository;
  final ProfileRepository _profileRepository;
  StreamSubscription<User?>? _authSubscription;

  StudentProfile? _profile;
  bool _isLoading = false;
  String? _errorMessage;

  StudentProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _profile != null;
  bool get isFirebaseReady => FirebaseBootstrap.isReady;
  String? get currentUid => _profile?.uid;

  void _listenToAuthState() {
    _authSubscription = _authRepository.authStateChanges().listen((user) async {
      if (user == null) {
        _profile = null;
        notifyListeners();
        return;
      }
      try {
        _profile = await _authRepository.fetchOrCreateProfile(user);
      } catch (e) {
        debugPrint('AuthViewModel profile load error: $e');
      }
      notifyListeners();
    });
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      _profile = await _authRepository.signIn(
        email: email,
        password: password,
      );
      _errorMessage = null;
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _friendlyAuthError(e);
      return false;
    } catch (e) {
      _errorMessage = 'Unable to sign in right now. Please try again.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signUp({
    required String fullName,
    required String email,
    required String password,
    required String schoolName,
  }) async {
    _setLoading(true);
    try {
      _profile = await _authRepository.signUp(
        fullName: fullName,
        email: email,
        password: password,
        schoolName: schoolName,
      );
      _errorMessage = null;
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _friendlyAuthError(e);
      return false;
    } catch (e) {
      _errorMessage = 'Unable to create your account right now.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    _setLoading(true);
    try {
      await _authRepository.sendPasswordResetEmail(email);
      _errorMessage = null;
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _friendlyAuthError(e);
      return false;
    } catch (_) {
      _errorMessage = 'Unable to send reset email right now.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateProfile(StudentProfile updated) async {
    _setLoading(true);
    try {
      await _profileRepository.updateProfile(updated);
      _profile = updated;
      _errorMessage = null;
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Bad state: ', '');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    _setLoading(true);
    try {
      await _authRepository.signOut();
      _profile = null;
      _errorMessage = null;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _friendlyAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'firebase-not-configured':
        return e.message ??
            'Firebase is not connected yet. Link your Firebase project first.';
      case 'invalid-email':
        return 'That email address does not look valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password. Please check and try again.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Please choose a stronger password (at least 6 characters).';
      case 'network-request-failed':
        return 'No internet connection. Please check your connection.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
