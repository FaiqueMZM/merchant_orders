import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// A push message shown to the user.
class PushNotification {
  const PushNotification({
    required this.title,
    required this.body,
    this.orderCode,
  });

  final String title;
  final String body;
  final String? orderCode;
}

class NotificationService {
  NotificationService({FirebaseMessaging? messaging})
    : _messaging = messaging ?? FirebaseMessaging.instance;

  static const String topic = 'orders';

  final FirebaseMessaging _messaging;

  Stream<PushNotification> get foregroundMessages =>
      FirebaseMessaging.onMessage.map(
        (message) => PushNotification(
          title: message.notification?.title ?? 'Order update',
          body: message.notification?.body ?? '',
          orderCode: message.data['orderCode'] as String?,
        ),
      );

  Future<void> enable() async {
    try {
      final settings = await _messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        debugPrint('Push: notification permission denied');
        return;
      }

      await _messaging.subscribeToTopic(topic);
      debugPrint('Push: subscribed to topic "$topic"');
    } catch (e) {
      debugPrint('Push: could not enable notifications: $e');
    }
  }

  Future<void> disable() async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
    } catch (e) {
      debugPrint('Push: could not disable notifications: $e');
    }
  }
}
