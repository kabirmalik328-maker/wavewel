import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';

class LocalNotificationService {
  LocalNotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();

    const settings = InitializationSettings(android: android, iOS: ios);

    await _plugin.initialize(
      settings,
      
      onDidReceiveNotificationResponse: (response) {},
    );
    
    
    try {
      
      
      
      
      
      
    } catch (e) {
      if (kDebugMode) debugPrint('Android notification permission request failed: $e');
    }

    // Ensure Android notification channel exists with sound enabled so
    // notifications produce an audible alert.
    try {
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (androidImpl != null) {
        const channel = AndroidNotificationChannel(
          'afiawellness_channel',
          'General',
          description: 'General notifications',
          importance: Importance.max,
          playSound: true,
        );
        await androidImpl.createNotificationChannel(channel);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to create Android notification channel: $e');
    }

    
    try {
      final iosImpl = _plugin
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
      await iosImpl?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (e) {
      if (kDebugMode) debugPrint('iOS notification permission request failed: $e');
    }
  }

  static Future<void> showNotification({
    required String id,
    required String title,
    String? body,
    Map<String, String?>? payload,
    bool playSound = true,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      'afiawellness_channel',
      'General',
      channelDescription: 'General notifications',
      importance: Importance.max,
      priority: Priority.high,
      playSound: playSound,
    );

    final iosDetails = DarwinNotificationDetails(presentSound: playSound);

    final details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    final intId = id.hashCode & 0x7fffffff;
    await _plugin.show(
      intId,
      title,
      body,
      details,
      payload: payload == null ? null : jsonEncode(payload),
    );
  }
}
