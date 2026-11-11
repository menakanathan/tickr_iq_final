import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// Top-level background entry point required by Flutter & FCM
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Handles notifications received while the app is terminated or in background
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _alertsChannel = AndroidNotificationChannel(
    'tickr_alerts_channel',
    'Tax & Stock Alerts',
    description: 'High-priority notifications for tax deadlines, price spikes, and wash sales.',
    importance: Importance.max,
    playSound: true,
  );

  /// Callback to forward notifications to AlertsBloc and navigation
  void Function(RemoteMessage message)? onMessageReceived;
  void Function(Map<String, dynamic> data)? onNotificationTapped;

  Future<void> initialize({
    void Function(RemoteMessage message)? onMessageReceived,
    void Function(Map<String, dynamic> data)? onNotificationTapped,
  }) async {
    this.onMessageReceived = onMessageReceived;
    this.onNotificationTapped = onNotificationTapped;

    // 1. Request iOS & Android 13+ runtime permissions
    final settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      // 2. Initialize local notifications for Android/iOS foreground banners
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosInit = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );

      await _localNotifications.initialize(
        const InitializationSettings(android: androidInit, iOS: iosInit),
        onDidReceiveNotificationResponse: (response) {
          if (response.payload != null) {
            try {
              final data = jsonDecode(response.payload!) as Map<String, dynamic>;
              this.onNotificationTapped?.call(data);
            } catch (_) {}
          }
        },
      );

      // Create Android channel
      final androidPlatform = _localNotifications.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidPlatform?.createNotificationChannel(_alertsChannel);

      // Enable heads-up display on iOS when app is in foreground
      await _fcm.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      // 3. Subscribe to broadcast alert topics
      await _fcm.subscribeToTopic('tax_deadlines');
      await _fcm.subscribeToTopic('portfolio_alerts');

      // 4. Retrieve FCM registration token (send to your backend if targeting specific users)
      //await _fcm.getToken();
      // print('FCM Device Token: $token');

      // 5. Setup foreground listener
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        _showForegroundNotification(message);
        this.onMessageReceived?.call(message);
      });

      // 6. Handle app opened from background state via notification tap
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        this.onNotificationTapped?.call(message.data);
      });

      // 7. Check if app was launched directly from terminated state via notification tap
      final initialMessage = await _fcm.getInitialMessage();
      if (initialMessage != null) {
        this.onNotificationTapped?.call(initialMessage.data);
      }
    }
  }

  /// Displays local heads-up notification while app is running in foreground
  void _showForegroundNotification(RemoteMessage message) {
    final notification = message.notification;
    if (notification != null) {
      _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _alertsChannel.id,
            _alertsChannel.name,
            channelDescription: _alertsChannel.description,
            importance: Importance.max,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: jsonEncode(message.data),
      );
    }
  }
}