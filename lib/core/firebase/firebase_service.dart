import 'dart:developer';

import 'package:injectable/injectable.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

@lazySingleton
class FirebaseReportService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  FirebaseReportService();

  Future<User?> _ensureAuthenticated() async {
    User? user = _auth.currentUser;
    if (user == null) {
      try {
        UserCredential userCredential = await _auth.signInAnonymously();
        user = userCredential.user;
      } catch (e) {
        log('[FIREBASE AUTH ERROR] $e');
        return null;
      }
    }
    return user;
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
