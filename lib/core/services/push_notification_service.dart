import 'dart:convert';
import 'dart:developer';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../constants/app_sharedPref_keys.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  log("Handling a background message: ${message.data}");
}

class PushNotificationService {
  static final PushNotificationService _instance = PushNotificationService._internal();
  factory PushNotificationService() => _instance;
  PushNotificationService._internal();

  // Store pending notification payload when app starts from terminated state
  static Map<String, dynamic>? pendingNotificationData;

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // Request permissions (primarily for iOS and Android 13+)
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      log('User granted permission ${settings.authorizationStatus}');
    } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
      log('User granted provisional permission ${settings.authorizationStatus}');
    } else {
      log('User declined or has not accepted permission ${settings.authorizationStatus}');
    }

    // Get FCM Token
    try {
      String? token = await _fcm.getToken();
      SharedPrefService.setString(AppSharedprefKeys.fcmToken, token ?? "");

      log("FCM Token: $token");
    } catch (e) {
      log("Error getting FCM token: $e");
    }

    // Initialize local notifications for showing foreground notifications
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const DarwinInitializationSettings initializationSettingsIOS = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _localNotifications.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        log("Notification response payload: ${response.payload}");
        if (response.payload != null && response.payload!.isNotEmpty) {
          try {
            final Map<String, dynamic> data = jsonDecode(response.payload!);
            final referenceType = data['referenceType']?.toString();
            final referenceId = data['referenceId']?.toString();
            final redirectScreen = data['redirectScreen']?.toString();

            NotificationRedirectionService.handleRedirection(
              referenceType: referenceType,
              referenceId: referenceId,
              redirectScreen: redirectScreen,
            );
          } catch (e) {
            log("Error parsing local notification response payload: $e");
          }
        }
      },
    );

    // Create high importance channel for Android
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel', // id
      'High Importance Notifications', // title
      description: 'This channel is used for important notifications.', // description
      importance: Importance.max,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    // Listen for foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      log("Got a message whilst in the foreground!");
      log("Message data: ${message.data}");

      if (message.notification != null) {
        log("Message also contained a notification: ${message.notification?.title}");
        _showLocalNotification(message, channel);
      }
    });

    // Listen for app opening from background state
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      log("App opened via notification: ${message.notification?.title}");
      _handlePushNotificationTap(message);
    });

    // Check if app was opened from a terminated state
    RemoteMessage? initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null) {
      log("App opened from terminated state via notification: ${initialMessage.notification?.title}");
      if (initialMessage.data.isNotEmpty) {
        pendingNotificationData = initialMessage.data;
      }
    }
  }

  void _handlePushNotificationTap(RemoteMessage message) {
    final data = message.data;
    final referenceType = data['referenceType']?.toString();
    final referenceId = data['referenceId']?.toString();
    final redirectScreen = data['redirectScreen']?.toString();

    NotificationRedirectionService.handleRedirection(
      referenceType: referenceType,
      referenceId: referenceId,
      redirectScreen: redirectScreen,
    );
  }

  // Checks and executes any pending notification redirection
  static void checkForPendingNotification() {
    if (pendingNotificationData != null) {
      log("Handling pending notification from terminated state: $pendingNotificationData");
      final data = pendingNotificationData!;
      pendingNotificationData = null; // Clear it to prevent multiple triggers

      final referenceType = data['referenceType']?.toString();
      final referenceId = data['referenceId']?.toString();
      final redirectScreen = data['redirectScreen']?.toString();

      NotificationRedirectionService.handleRedirection(
        referenceType: referenceType,
        referenceId: referenceId,
        redirectScreen: redirectScreen,
      );
    }
  }

  Future<void> _showLocalNotification(RemoteMessage message, AndroidNotificationChannel channel) async {
    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;

    if (notification != null) {
      _localNotifications.show(
        id: notification.hashCode,
        title: notification.title,
        body: notification.body,
        payload: jsonEncode(message.data),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channel.id,
            channel.name,
            channelDescription: channel.description,
            icon: android?.smallIcon ?? '@mipmap/ic_launcher',
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
      );
    }
  }
}
