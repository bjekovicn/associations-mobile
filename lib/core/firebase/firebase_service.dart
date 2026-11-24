import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class FirebaseReportService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  FirebaseReportService();

  Future<User?>? _pendingSignIn;

  Future<User?> _ensureAuthenticated() {
    final user = _auth.currentUser;
    if (user != null) {
      return Future.value(user);
    }

    // Concurrent callers share one sign-in, so they cannot create two
    // different anonymous users.
    return _pendingSignIn ??= _signInAnonymously().whenComplete(() {
      _pendingSignIn = null;
    });
  }

  Future<User?> _signInAnonymously() async {
    try {
      final userCredential = await _auth.signInAnonymously();
      return userCredential.user;
    } catch (e) {
      log('[FIREBASE AUTH ERROR] $e');
      return null;
    }
  }

  Future<void> reportAssociation({
    required String association,
    required String category,
    required String report,
  }) async {
    final user = await _ensureAuthenticated();

    if (user == null) {
      throw Exception('Firebase authentication failed - cannot submit report');
    }

    try {
      await _firestore.collection('association_reports').add({
        'association': association,
        'category': category,
        'report': report,
        'timestamp': FieldValue.serverTimestamp(),
        'userUuid': user.uid,
      });
    } catch (e) {
      log('[FIREBASE REPORT ERROR] $e');
      rethrow;
    }
  }

  Future<void> sendGeneralFeedback({
    required String comment,
  }) async {
    final user = await _ensureAuthenticated();

    if (user == null) {
      throw Exception(
          'Firebase authentication failed - cannot submit feedback');
    }

    try {
      await _firestore.collection('general_feedback').add({
        'comment': comment,
        'timestamp': FieldValue.serverTimestamp(),
        'userUuid': user.uid,
      });
    } catch (e) {
      log('[FIREBASE FEEDBACK ERROR] $e');
      rethrow;
    }
  }
}
