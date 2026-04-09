import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';

typedef LocalNotificationTapHandler =
  void Function(Map<String, dynamic>? payload);

class LocalNotificationService {
  LocalNotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;
  static LocalNotificationTapHandler? _tapHandler;
  static Map<String, dynamic>? _pendingTapPayload;
  static bool _hasPendingTap = false;

  static void setTapHandler(LocalNotificationTapHandler handler) {
    _tapHandler = handler;

    if (_hasPendingTap) {
      final payload = _pendingTapPayload;
      _hasPendingTap = false;
      _pendingTapPayload = null;
      _dispatchTap(payload);
    }
  }

  static void _dispatchTap(Map<String, dynamic>? payload) {
    final handler = _tapHandler;
    if (handler == null) {
      _hasPendingTap = true;
      _pendingTapPayload = payload;
      return;
    }

    scheduleMicrotask(() => handler(payload));
  }

  static Map<String, dynamic>? _decodePayload(String? rawPayload) {
    if (rawPayload == null || rawPayload.trim().isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(rawPayload);
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {}

    return {'rawPayload': rawPayload};
  }

  static void _handleNotificationTapResponse(NotificationResponse response) {
    final payload = _decodePayload(response.payload);
    _dispatchTap(payload);
  }

  static Future<void> init() async {
    if (_initialized) return;

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();

    const settings = InitializationSettings(android: android, iOS: ios);

    await _plugin.initialize(
      settings,

      onDidReceiveNotificationResponse: _handleNotificationTapResponse,
    );

    _initialized = true;

    try {
      final launchDetails = await _plugin.getNotificationAppLaunchDetails();
      final response = launchDetails?.notificationResponse;
      if (launchDetails?.didNotificationLaunchApp == true &&
          response != null) {
        _handleNotificationTapResponse(response);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to read launch notification details: $e');
      }
    }

    try {} catch (e) {
      if (kDebugMode) {
        debugPrint('Android notification permission request failed: $e');
      }
    }

    try {
      final androidImpl = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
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
      if (kDebugMode) {
        debugPrint('Failed to create Android notification channel: $e');
      }
    }
  }

  static Future<bool> requestNotificationPermission() async {
    bool granted = true;

    try {
      final androidImpl = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final androidResult = await androidImpl?.requestNotificationsPermission();
      if (androidResult != null) {
        granted = granted && androidResult;
      }
    } catch (e) {
      granted = false;
      if (kDebugMode) {
        debugPrint('Android notification permission request failed: $e');
      }
    }

    try {
      final iosImpl = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      final iosResult = await iosImpl?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      if (iosResult != null) {
        granted = granted && iosResult;
      }
    } catch (e) {
      granted = false;
      if (kDebugMode) {
        debugPrint('iOS notification permission request failed: $e');
      }
    }

    return granted;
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

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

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
