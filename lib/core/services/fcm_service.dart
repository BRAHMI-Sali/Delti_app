import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../firebase_options.dart';

/// Top-level background handler required by firebase_messaging.
/// It must be a top-level function and have this pragma.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Background isolate may not have Firebase initialized yet.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // For notification messages, Android/iOS system usually shows the
  // notification automatically when app is in background/terminated.
  // We avoid showing a duplicate local notification here.
  debugPrint('[FCM] Background message: ${message.messageId}');
}

class FcmService {
  FcmService({
    required Future<void> Function(RemoteMessage message) onMessageReceived,
    required void Function(RemoteMessage message) onNotificationTap,
  })  : _onMessageReceived = onMessageReceived,
        _onNotificationTap = onNotificationTap;

  final Future<void> Function(RemoteMessage message) _onMessageReceived;
  final void Function(RemoteMessage message) _onNotificationTap;

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'delti_alerts_channel', // id
    'Delti Alerts', // name
    description: 'Queue and service alerts for Delti',
    importance: Importance.high,
  );

  static const AndroidInitializationSettings _androidInit =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  Future<void> initialize() async {
    await _requestPermission();
    await _initializeLocalNotifications();
    await _createAndroidChannel();
    await _getAndLogToken();
    _listenForTokenRefresh();
    _listenForForegroundMessages();
    _listenForNotificationTaps();
    await _handleInitialMessage();
  }

  Future<void> _requestPermission() async {
    // On Android 13+ this triggers the POST_NOTIFICATIONS permission prompt.
    final NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    debugPrint('[FCM] Permission: ${settings.authorizationStatus}');
  }

  Future<void> _initializeLocalNotifications() async {
    const InitializationSettings initSettings =
        InitializationSettings(android: _androidInit);

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        final payload = response.payload;
        if (payload == null || payload.isEmpty) return;
        try {
          final Map<String, dynamic> data =
              Map<String, dynamic>.from(jsonDecode(payload) as Map);
          _onNotificationTap(RemoteMessage(data: data.map((k, v) => MapEntry(k, '$v'))));
        } catch (e) {
          debugPrint('[FCM] Invalid notification payload: $e');
        }
      },
    );
  }

  Future<void> _createAndroidChannel() async {
    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(_channel);
  }

  Future<void> _getAndLogToken() async {
    try {
      final String? token = await _messaging.getToken();
      debugPrint('[FCM] Device token: $token');
      // In a real app this token would be sent to your backend so the server
      // can target this device. We do NOT send it anywhere in this local app.
    } catch (e) {
      debugPrint('[FCM] Could not get token: $e');
    }
  }

  void _listenForTokenRefresh() {
    _messaging.onTokenRefresh.listen((String token) {
      debugPrint('[FCM] Token refreshed: $token');
      // Would be sent to backend in a real hosted setup.
    });
  }

  void _listenForForegroundMessages() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      debugPrint('[FCM] Foreground message: ${message.messageId}');
      await _onMessageReceived(message);
      await _showForegroundNotification(message);
    });
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    final RemoteNotification? notification = message.notification;
    // If it's a pure data message with no notification payload, still show a
    // simple local notification when title/body are present in data.
    final String title =
        notification?.title ?? (message.data['title']?.toString() ?? 'Delti');
    final String body =
        notification?.body ?? (message.data['body']?.toString() ?? 'You have a new alert.');

    if (title.isEmpty && body.isEmpty) return;

    final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      _channel.id,
      _channel.name,
      channelDescription: _channel.description,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    final NotificationDetails details = NotificationDetails(android: androidDetails);

    await _localNotifications.show(
      message.hashCode,
      title,
      body,
      details,
      payload: jsonEncode(message.data),
    );
  }

  void _listenForNotificationTaps() {
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('[FCM] Notification opened app: ${message.messageId}');
      _onNotificationTap(message);
    });
  }

  Future<void> _handleInitialMessage() async {
    // App was launched from terminated state by tapping a notification.
    final RemoteMessage? message = await _messaging.getInitialMessage();
    if (message != null) {
      debugPrint('[FCM] Initial message: ${message.messageId}');
      _onNotificationTap(message);
    }
  }
}
