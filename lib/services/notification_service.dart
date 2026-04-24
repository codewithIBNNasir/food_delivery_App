import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<void> initialise() async {
    try {
      await _messaging.requestPermission();
      FirebaseMessaging.onMessage.listen((message) {
        if (kDebugMode) {
          debugPrint('FCM message: ${message.notification?.title}');
        }
      });
    } catch (_) {}
  }
}
