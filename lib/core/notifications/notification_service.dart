import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

// A push message shown to the user.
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

  bool _pendingOpen = false;

  Stream<PushNotification> get foregroundMessages =>
      FirebaseMessaging.onMessage.map(
        (message) => PushNotification(
          title: message.notification?.title ?? 'Order update',
          body: message.notification?.body ?? '',
          orderCode: message.data['orderCode'] as String?,
        ),
      );

  Stream<void> get openedFromBackground =>
      FirebaseMessaging.onMessageOpenedApp.map((_) {});

  Future<bool> launchedFromNotification() async {
    try {
      return await _messaging.getInitialMessage() != null;
    } catch (e) {
      debugPrint('Push: could not read the launch notification: $e');
      return false;
    }
  }

  void holdOpen() => _pendingOpen = true;

  bool takePendingOpen() {
    // A notification tap that arrived before login; followed at the dashboard.
    final pending = _pendingOpen;
    _pendingOpen = false;
    return pending;
  }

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
