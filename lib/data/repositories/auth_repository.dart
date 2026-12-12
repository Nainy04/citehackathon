import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';
import '../models/app_user.dart';
import 'firestore_errors.dart';

/// Firebase Authentication (email/password) plus the user's profile document.
class AuthRepository {
  AuthRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  bool get isSignedIn => _auth.currentUser != null;

  AppUser? get currentUser {
    final user = _auth.currentUser;
    if (user == null) return null;
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? '',
    );
  }

  /// The signed-in user's uid, or an error if nobody is signed in.
  String get requireUid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw const AppException(
        AppErrorType.auth,
        'Your session has ended. Please log in again.',
      );
    }
    return uid;
  }

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password)
          .timeout(AppConstants.networkTimeout);
      final user = credential.user!;
      await user.updateDisplayName(name);
      await _ensureProfile(user.uid, name: name, email: email);
      return AppUser(uid: user.uid, email: email, displayName: name);
    } on FirebaseAuthException catch (e) {
      throw AppException(AppErrorType.auth, _authMessage(e));
    } on FirebaseException catch (e) {
      throw AppException(AppErrorType.unknown, firestoreMessage(e));
    } on TimeoutException {
      throw const AppException(
        AppErrorType.timeout,
        'Registration took too long. Check your internet and try again.',
      );
    }
  }

  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth
          .signInWithEmailAndPassword(email: email, password: password)
          .timeout(AppConstants.networkTimeout);
      final user = credential.user!;
      await _ensureProfile(
        user.uid,
        name: user.displayName ?? '',
        email: user.email ?? email,
      );
      return AppUser(
        uid: user.uid,
        email: user.email ?? email,
        displayName: user.displayName ?? '',
      );
    } on FirebaseAuthException catch (e) {
      throw AppException(AppErrorType.auth, _authMessage(e));
    } on FirebaseException catch (e) {
      throw AppException(AppErrorType.unknown, firestoreMessage(e));
    } on TimeoutException {
      throw const AppException(
        AppErrorType.timeout,
        'Login took too long. Check your internet and try again.',
      );
    }
  }

  Future<void> logout() => _auth.signOut();

  /// Creates `users/{uid}` with zeroed stats the first time.
  Future<void> _ensureProfile(
    String uid, {
    required String name,
    required String email,
  }) async {
    final ref = _firestore.collection('users').doc(uid);
    final snapshot = await ref.get().timeout(AppConstants.networkTimeout);
    if (snapshot.exists) return;
    await ref
        .set(<String, dynamic>{
          'displayName': name,
          'email': email,
          'createdAt': FieldValue.serverTimestamp(),
          'totalPoints': 0,
          'totalSessions': 0,
          'totalFocusMinutes': 0,
          'currentStreak': 0,
          'longestStreak': 0,
          'lastStudyDay': null,
          'dailyGoalMinutes': AppConstants.defaultDailyGoalMinutes,
          'activeSessionId': null,
          'activeDeviceId': null,
          'lastCompletedSessionId': null,
        })
        .timeout(AppConstants.networkTimeout);
  }

  String _authMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'email-already-in-use':
        return 'An account already exists for that email. Try logging in.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Wait a moment and try again.';
      case 'network-request-failed':
        return 'No internet connection. Please connect and try again.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled in Firebase yet.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}
