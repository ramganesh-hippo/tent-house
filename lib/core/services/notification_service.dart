// lib/core/services/notification_service.dart

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../constants/app_constants.dart';

// Top-level function — required for FCM background isolate.
@pragma('vm:entry-point')
Future<void> fcmBackgroundHandler(RemoteMessage message) async {}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final _fcm = FirebaseMessaging.instance;
  final _localNotif = FlutterLocalNotificationsPlugin();

  static const _channelId   = 'tenthouse_channel';
  static const _channelName = 'TentHouse Notifications';

  bool _initialized = false;

  // ── Navigation tap stream ───────────────────────────────────────────────────
  // Dashboards subscribe to this and switch to the bookings tab on any event.
  final _navController = StreamController<Map<String, String>>.broadcast();
  Stream<Map<String, String>> get onNotificationTap => _navController.stream;

  void _emitNav(Map<dynamic, dynamic> raw) {
    if (_navController.isClosed) return;
    _navController.add(raw.map((k, v) => MapEntry(k.toString(), v.toString())));
  }

  // ── Initialisation ─────────────────────────────────────────────────────────
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    // Permission (Android 13+ / iOS)
    await _fcm.requestPermission(alert: true, badge: true, sound: true);

    // Background handler must be registered before anything else
    FirebaseMessaging.onBackgroundMessage(fcmBackgroundHandler);

    // Local notifications — register tap callback here
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _localNotif.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
      onDidReceiveNotificationResponse: (details) {
        // Tapped a local notification (foreground FCM → local notif)
        final payload = details.payload;
        if (payload != null) {
          try {
            final data = jsonDecode(payload) as Map<String, dynamic>;
            _emitNav(data);
          } catch (_) {}
        }
      },
    );

    // Android high-importance channel
    if (Platform.isAndroid) {
      const channel = AndroidNotificationChannel(
        _channelId,
        _channelName,
        importance: Importance.high,
        playSound: true,
      );
      await _localNotif
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }

    // Foreground FCM — show local notification with payload so tap works
    FirebaseMessaging.onMessage.listen((message) {
      final title = message.notification?.title;
      final body  = message.notification?.body;
      if (title != null && body != null) {
        showLocalNotification(
          title: title,
          body: body,
          id: message.messageId.hashCode,
          payload: jsonEncode(message.data),
        );
      }
    });

    // Background → foreground via notification tap
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _emitNav(message.data);
    });

    // Terminated app launched via notification tap
    final initial = await _fcm.getInitialMessage();
    if (initial != null) {
      // Short delay so the widget tree is ready before the stream emits
      Future.delayed(const Duration(milliseconds: 600), () => _emitNav(initial.data));
    }
  }

  // ── FCM Token ──────────────────────────────────────────────────────────────
  Future<void> saveToken(String uid) async {
    final token = await _fcm.getToken();
    if (token != null) await _writeToken(uid, token);
    _fcm.onTokenRefresh.listen((t) => _writeToken(uid, t));
  }

  Future<void> _writeToken(String uid, String token) async {
    await FirebaseFirestore.instance
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .update({'fcmToken': token});
  }

  Future<void> clearToken(String uid) async {
    try {
      await FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .update({'fcmToken': FieldValue.delete()});
    } catch (_) {}
    await _fcm.deleteToken();
  }

  // ── Local notification display ─────────────────────────────────────────────
  Future<void> showLocalNotification({
    required String title,
    required String body,
    int id = 0,
    String? payload,
  }) async {
    await _localNotif.show(
      id,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: payload,
    );
  }
}
