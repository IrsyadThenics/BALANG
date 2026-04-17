import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';
import 'dart:async';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    // Basic FCM setup
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Ambil Token untuk testing (Cari tulisan ini di terminal nanti!)
    String? token = await messaging.getToken();
    debugPrint("------------------------------------------");
    debugPrint("FCM TOKEN: $token");
    debugPrint("------------------------------------------");

    // Local notifications are primarily for mobile
    // We use a dynamic cast to bypass strict compilation checks for the web platform,
    // which can sometimes have mismatched plugin stubs.
    if (!kIsWeb) {
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      
      const DarwinInitializationSettings initializationSettingsIOS =
          DarwinInitializationSettings();

      const InitializationSettings initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsIOS,
      );

      final dynamic plugin = _localNotificationsPlugin;
      try {
        await plugin.initialize(
          settings: initializationSettings,
          onDidReceiveNotificationResponse: (NotificationResponse response) {
            // Handle notification tap
          },
        );

        // Create Notification Channel for Android
        if (defaultTargetPlatform == TargetPlatform.android) {
          const AndroidNotificationChannel channel = AndroidNotificationChannel(
            'high_importance_channel',
            'High Importance Notifications',
            description: 'This channel is used for important notifications.',
            importance: Importance.high,
          );

          await plugin
              .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin>()
              ?.createNotificationChannel(channel);
        }
      } catch (e) {
        debugPrint('Error initializing local notifications: $e');
      }
    }

    // Subscribe to topic
    try {
      if (!kIsWeb) {
        await FirebaseMessaging.instance.subscribeToTopic('all_reports');
      }
    } catch (e) {
      debugPrint('Error subscribing to topic: $e');
    }

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      RemoteNotification? notification = message.notification;
      
      if (notification != null && !kIsWeb) {
        final dynamic plugin = _localNotificationsPlugin;
        plugin.show(
          notification.hashCode,
          notification.title,
          notification.body,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'high_importance_channel',
              'High Importance Notifications',
              importance: Importance.high,
              priority: Priority.high,
              icon: '@mipmap/ic_launcher',
            ),
          ),
        );
      } else if (notification != null && kIsWeb) {
        debugPrint('Foreground notification on web: ${notification.title}');
      }
    });
  }

  static Future<void> showNotification({required String title, required String body}) async {
    final dynamic plugin = _localNotificationsPlugin;
    await plugin.show(
      title.hashCode,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'high_importance_channel',
          'High Importance Notifications',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );
  }

  @pragma('vm:entry-point')
  static Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
    debugPrint("Handling a background message: ${message.messageId}");
  }
}
