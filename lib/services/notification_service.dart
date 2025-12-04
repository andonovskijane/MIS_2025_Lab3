import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'api_service.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  final ApiService _apiService = ApiService();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  /// Initialize notifications service
  Future<void> initialize() async {
    // Initialize timezone
    tz.initializeTimeZones();

    // Request notification permissions for iOS
    await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    // Initialize local notifications
    const AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosInitializationSettings =
        DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: androidInitializationSettings,
      iOS: iosInitializationSettings,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _handleNotificationResponse,
    );

    // Handle foreground notifications
    FirebaseMessaging.onMessage.listen(_handleForegroundNotification);

    // Handle background notifications
    FirebaseMessaging.onBackgroundMessage(_handleBackgroundNotification);

    // Schedule daily recipe notification
    await scheduleDailyRecipeNotification();
  }

  /// Handle notification response when user taps on notification
  void _handleNotificationResponse(NotificationResponse response) {
    // Handle notification tap
    // ignore: avoid_print
    print('Notification tapped: ${response.payload}');
  }

  /// Handle foreground notifications
  void _handleForegroundNotification(RemoteMessage message) {
    // ignore: avoid_print
    print('Handling foreground notification: ${message.messageId}');
    _showNotification(
      title: message.notification?.title ?? 'Meal of the Day',
      body: message.notification?.body ?? 'Check out today\'s recipe!',
    );
  }

  /// Handle background notifications
  static Future<void> _handleBackgroundNotification(RemoteMessage message) async {
    // ignore: avoid_print
    print('Handling background notification: ${message.messageId}');
  }

  /// Show local notification
  Future<void> _showNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
      'meal_app_channel',
      'Meal of the Day',
      channelDescription: 'Notifications for meal recommendations',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );

    const DarwinNotificationDetails iosNotificationDetails =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: iosNotificationDetails,
    );

    await _flutterLocalNotificationsPlugin.show(
      0,
      title,
      body,
      notificationDetails,
      payload: payload,
    );
  }

  /// Schedule daily recipe notification at a specific time
  Future<void> scheduleDailyRecipeNotification({
    int hour = 9, // Default 9 AM
    int minute = 0,
  }) async {
    try {
      // Get a random meal
      final randomMeal = await _apiService.fetchRandomMeal();

      // Calculate next occurrence of the specified time
      final now = tz.TZDateTime.now(tz.local);
      var scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );

      // If the time has already passed today, schedule for tomorrow
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      // Schedule the notification
      await _flutterLocalNotificationsPlugin.zonedSchedule(
        0,
        'Recipe of the Day',
        randomMeal.strMeal,
        scheduledDate,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'meal_app_channel',
            'Meal of the Day',
            channelDescription: 'Notifications for meal recommendations',
            importance: Importance.max,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.alarmClock,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );

      // ignore: avoid_print
      print('Daily notification scheduled for $scheduledDate');
    } catch (e) {
      // ignore: avoid_print
      print('Error scheduling daily notification: $e');
    }
  }

  /// Get FCM token
  Future<String?> getFCMToken() async {
    try {
      return await _firebaseMessaging.getToken();
    } catch (e) {
      // ignore: avoid_print
      print('Error getting FCM token: $e');
      return null;
    }
  }
}
