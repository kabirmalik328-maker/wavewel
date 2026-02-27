import 'package:afiawellness/core/components/app_page_transitions.dart';
import 'package:afiawellness/core/services/sahha_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:afiawellness/core/services/session_refresh_service.dart';
import 'package:flutter/foundation.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'core/services/supabase_service.dart';
import 'core/config/app_router.dart';
import 'features/authentication/viewmodel/auth_provider.dart';
import 'features/authentication/viewmodel/language_provider.dart';
import 'features/authentication/viewmodel/onboarding_provider.dart';
import 'features/authentication/viewmodel/email_verification_provider.dart';
import 'features/authentication/viewmodel/biometric_provider.dart';
import 'features/authentication/viewmodel/splash_provider.dart';
import 'features/authentication/viewmodel/loading_provider.dart';
import 'features/home/viewmodel/home_provider.dart';
import 'features/notifications/viewmodel/notification_provider.dart';
import 'features/profile/viewmodel/profile_provider.dart';
import 'features/settings/viewmodel/account_settings_provider.dart';
import 'core/services/local_notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  try {
    await Firebase.initializeApp();
    await SupabaseService.init().timeout(const Duration(seconds: 8));
  } catch (e) {
    debugPrint('Supabase init timeout/error: $e');
    SupabaseService.init();
  }

  try {
    await LocalNotificationService.init();
  } catch (e) {
    debugPrint('LocalNotificationService init failed: $e');
  }

  SupabaseService.auth.onAuthStateChange.listen((authState) {
    if (authState.session != null) {
      SessionRefreshService.start();
    } else {
      SessionRefreshService.stop();
    }

    // When a user signs in for the first time, ensure they have a Sahha profile
    try {
      if (authState.event == 'SIGNED_IN' && authState.session != null) {
        () async {
          try {
            final user = SupabaseService.currentUser;
            if (user == null) return;
            // Ensure a minimal profiles row exists so subsequent queries don't return 0 rows
            try {
              await SupabaseService.upsertProfile(id: user.id, email: user.email);
            } catch (e) {
              if (kDebugMode) debugPrint('Failed to create minimal profile row: $e');
            }

              // Ensure Sahha SDK is configured and then ensure the Sahha profile
              try {
                await SahhaService.configure();
              } catch (e) {
                if (kDebugMode) debugPrint('SahhaService.configure failed: $e');
              }

              final profile = await SupabaseService.getProfile();
              final sahhaId = profile?['sahha_profile_id']?.toString();
              if (sahhaId == null || sahhaId.trim().isEmpty) {
                await SupabaseService.ensureSahhaProfile();
              }
          } catch (_) {}
        }();
      }
    } catch (_) {}
  });

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();

    // Configure Sahha (use sandbox for testing)
    try {
      SahhaFlutter.configure(environment: SahhaEnvironment.sandbox)
          .then((success) => debugPrint('Sahha configured: $success'))
          .catchError(
            (error, st) => debugPrint('Sahha configure error: $error'),
          );
    } catch (e) {
      if (kDebugMode) debugPrint('Sahha configure failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(393, 852),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => AuthProvider()),
            ChangeNotifierProvider(create: (_) => LanguageProvider()),
            ChangeNotifierProvider(create: (_) => OnboardingProvider()),
            ChangeNotifierProvider(create: (_) => EmailVerificationProvider()),
            ChangeNotifierProvider(create: (_) => BiometricProvider()),
            ChangeNotifierProvider(create: (_) => SplashProvider()),
            ChangeNotifierProvider(create: (_) => LoadingProvider()),
            ChangeNotifierProvider(create: (_) => HomeProvider()),
            ChangeNotifierProvider(create: (_) => NotificationProvider()),
            ChangeNotifierProvider(create: (_) => ProfileProvider()),
            ChangeNotifierProvider(create: (_) => AccountSettingsProvider()),
          ],
          child: Builder(
            builder: (ctx) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                try {
                  final homeProv = Provider.of<HomeProvider>(
                    ctx,
                    listen: false,
                  );
                  final notifProv = Provider.of<NotificationProvider>(
                    ctx,
                    listen: false,
                  );
                  homeProv.attachNotificationProvider(notifProv);

                  // Ensure HomeProvider initializes after auth/session is ready.
                  () async {
                    try {
                      await homeProv.initialize();
                    } catch (e) {
                      if (kDebugMode)
                        debugPrint('HomeProvider.initialize failed: $e');
                    }
                  }();

                  // Firebase Messaging setup: request permission, register token,
                  // and handle incoming messages to show local notifications
                  () async {
                    try {
                      final messaging = FirebaseMessaging.instance;

                      await messaging.requestPermission(
                        alert: true,
                        badge: true,
                        sound: true,
                      );

                      // register token with server if user signed in
                      try {
                        final token = await messaging.getToken();
                        if (token != null) {
                          final user = SupabaseService.auth.currentUser;
                          if (user != null) {
                            try {
                              await SupabaseService.client
                                  .from('profiles')
                                  .upsert({
                                    'id': user.id,
                                    'fcm_token': token,
                                  }, onConflict: 'id');
                            } catch (_) {}
                          }
                        }
                      } catch (_) {}

                      FirebaseMessaging.onMessage.listen((
                        RemoteMessage message,
                      ) {
                        try {
                          final title =
                              message.notification?.title ?? 'Notification';
                          final body = message.notification?.body ?? '';
                          LocalNotificationService.showNotification(
                            id:
                                message.messageId ??
                                DateTime.now().millisecondsSinceEpoch
                                    .toString(),
                            title: title,
                            body: body,
                          );
                        } catch (_) {}
                        try {
                          notifProv.refreshNotifications();
                        } catch (_) {}
                      });

                      FirebaseMessaging.onMessageOpenedApp.listen((
                        RemoteMessage message,
                      ) {
                        try {
                          notifProv.refreshNotifications();
                        } catch (_) {}
                      });
                    } catch (e) {
                      if (kDebugMode) debugPrint('FCM setup failed: $e');
                    }
                  }();
                } catch (_) {}
              });
              return MaterialApp.router(
                key: const ValueKey('AppRouter'),
                routerConfig: AppRouter.router,
                debugShowCheckedModeBanner: false,
                locale: context.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
                theme: ThemeData(
                  fontFamily: 'Inter',
                  useMaterial3: true,
                  textTheme: const TextTheme(
                    titleMedium: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                    ),
                    titleSmall: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  pageTransitionsTheme: PageTransitionsTheme(
                    builders: {
                      TargetPlatform.android: const AppPageTransitionsBuilder(),
                      TargetPlatform.iOS: const AppPageTransitionsBuilder(),
                      TargetPlatform.linux: const AppPageTransitionsBuilder(),
                      TargetPlatform.macOS: const AppPageTransitionsBuilder(),
                      TargetPlatform.windows: const AppPageTransitionsBuilder(),
                    },
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
