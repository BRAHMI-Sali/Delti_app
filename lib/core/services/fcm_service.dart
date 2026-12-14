import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../features/client/presentation/logic/client_logic.dart';
import '../../firebase_options.dart';

/// Top-level background handler required by firebase_messaging.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('[FCM] Background message: ${message.messageId}');
}

class FcmService {
  FcmService({
    required Future<void> Function(RemoteMessage message) onMessageReceived,
    required void Function(RemoteMessage message) onNotificationTap,
  }) : _onMessageReceived = onMessageReceived,
       _onNotificationTap = onNotificationTap;

  /// Holds the latest FCM token in memory so booking & reminder calls can send it.
  static String? currentToken;

  final Future<void> Function(RemoteMessage message) _onMessageReceived;
  final void Function(RemoteMessage message) _onNotificationTap;

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'delti_alerts_channel',
    'Delti Alerts',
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
    final NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    debugPrint('[FCM] Permission: ${settings.authorizationStatus}');
  }

  Future<void> _initializeLocalNotifications() async {
    const InitializationSettings initSettings = InitializationSettings(
      android: _androidInit,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        final payload = response.payload;
        if (payload == null || payload.isEmpty) return;
        try {
          final Map<String, dynamic> data = Map<String, dynamic>.from(
            jsonDecode(payload) as Map,
          );
          _onNotificationTap(
            RemoteMessage(data: data.map((k, v) => MapEntry(k, '$v'))),
          );
        } catch (e) {
          debugPrint('[FCM] Invalid notification payload: $e');
        }
      },
    );
  }

  Future<void> _createAndroidChannel() async {
    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidPlugin?.createNotificationChannel(_channel);
  }

  Future<void> _getAndLogToken() async {
    try {
      final String? token = await _messaging.getToken();
      currentToken = token;
      debugPrint('[FCM] Device token: $token');
      if (token != null && token.isNotEmpty) {
        await ClientLogic.syncFcmToken(token);
      }
    } catch (e) {
      debugPrint('[FCM] Could not get token: $e');
    }
  }

  void _listenForTokenRefresh() {
    _messaging.onTokenRefresh.listen((String token) async {
      currentToken = token;
      debugPrint('[FCM] Token refreshed: $token');
      if (token.isNotEmpty) {
        await ClientLogic.syncFcmToken(token);
      }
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
    final String title =
        notification?.title ?? (message.data['title']?.toString() ?? 'Delti');
    final String body =
        notification?.body ??
        (message.data['body']?.toString() ?? 'You have a new alert.');

    if (title.isEmpty && body.isEmpty) return;

    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        );

    final NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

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
    final RemoteMessage? message = await _messaging.getInitialMessage();
    if (message != null) {
      debugPrint('[FCM] Initial message: ${message.messageId}');
      _onNotificationTap(message);
    }
  }
}
