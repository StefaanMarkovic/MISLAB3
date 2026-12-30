
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class PushMessagingService {
  PushMessagingService._();

  static final instance = PushMessagingService._();

  VoidCallback? onOpenRandomRecipe;
  bool openedFromPush = false;

  Future<void> initialize() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;

    final messaging = FirebaseMessaging.instance;

    messaging.onRegistered.listen(
          (String installationId) {
        if (kDebugMode) {
          debugPrint('Firebase Installation ID: $installationId');
        }
      },
      onError: (Object error) {
        debugPrint('FCM registration failed: $error');
      },
    );

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('FCM message received: ${message.notification?.title}');
    });

    FirebaseMessaging.onMessageOpenedApp.listen((_) {
      onOpenRandomRecipe?.call();
    });

    openedFromPush = await messaging.getInitialMessage() != null;
    await messaging.register();
  }
}