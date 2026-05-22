// lib/data/repositories/notification_repository.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/app_notification_model.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/fcm_sender.dart';

class NotificationRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference _userNotifs(String uid) => _firestore
      .collection(AppConstants.usersCollection)
      .doc(uid)
      .collection('notifications');

  // Write a notification doc (for in-app list) AND send an FCM push
  // directly to the target device — works on the FREE Spark plan.
  Future<void> sendNotification({
    required String toUid,
    required String title,
    required String body,
    required String type,
    required String bookingId,
  }) async {
    // 1. Persist in Firestore so the in-app notification list shows it.
    //    Wrapped in try/catch so a rules misconfiguration never crashes the app.
    try {
      await _userNotifs(toUid).add({
        'title': title,
        'body': body,
        'type': type,
        'bookingId': bookingId,
        'isRead': false,
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      // Firestore write failed (e.g. rules not yet published). Still attempt push.
      debugPrint('Notification Firestore write failed: $e');
    }

    // 2. Look up the target user's FCM token and send a push notification
    //    so the device is notified even when the app is closed.
    try {
      final userDoc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(toUid)
          .get();
      if (!userDoc.exists) return;
      final fcmToken = (userDoc.data() ?? {})['fcmToken'] as String?;
      if (fcmToken != null && fcmToken.isNotEmpty) {
        await FcmSender.sendToDevice(
          fcmToken: fcmToken,
          title: title,
          body: body,
          type: type,
          bookingId: bookingId,
        );
      }
    } catch (_) {
      // Push failure is non-fatal.
    }
  }

  Stream<List<AppNotificationModel>> getNotificationsStream(String uid) =>
      _userNotifs(uid)
          .orderBy('createdAt', descending: true)
          .limit(50)
          .snapshots()
          .map((snap) => snap.docs
              .map((d) => AppNotificationModel.fromMap(
                  d.data() as Map<String, dynamic>, d.id))
              .toList());

  Future<void> markAllRead(String uid) async {
    final snap =
        await _userNotifs(uid).where('isRead', isEqualTo: false).get();
    if (snap.docs.isEmpty) return;
    final batch = _firestore.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }
}
