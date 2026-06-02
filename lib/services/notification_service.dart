import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../core/constants.dart';
import 'auth_service.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(
    RemoteMessage msg) async {}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final _fcm     = FirebaseMessaging.instance;
  final _tapCtrl =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get tapStream => _tapCtrl.stream;

  Future<void> initialize() async {
    try {
      await _fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      // Token
      final token = await _fcm.getToken();
      if (token != null) await _saveToken(token);
      _fcm.onTokenRefresh.listen(_saveToken);

      // Messages
      FirebaseMessaging.onMessage.listen(_handleTap);
      FirebaseMessaging.onMessageOpenedApp.listen(_handleTap);

      // App lancée depuis notification
      final init = await _fcm.getInitialMessage();
      if (init != null) _handleTap(init);

    } catch (e) {
      // Ignore errors on web
      if (kDebugMode) print('Notification init error: $e');
    }
  }

  Future<void> _saveToken(String t) async {
    try {
      await AuthService.instance.updateFcmToken(t);
    } catch (_) {}
  }

  void _handleTap(RemoteMessage m) => _tapCtrl.add(m.data);

  Future<void> subscribeToConv(String id) async {
    if (kIsWeb) return;
    try {
      await _fcm.subscribeToTopic(
          '${AppConstants.fcmTopicPrefix}$id');
    } catch (_) {}
  }

  Future<void> unsubscribeFromConv(String id) async {
    if (kIsWeb) return;
    try {
      await _fcm.unsubscribeFromTopic(
          '${AppConstants.fcmTopicPrefix}$id');
    } catch (_) {}
  }
}