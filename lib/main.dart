import 'package:afiawellness/core/components/app_page_transitions.dart';
import 'package:afiawellness/core/services/sahha_service.dart';
import 'package:afiawellness/core/services/sahha_sensors_service.dart';
import 'package:afiawellness/features/demographics/model/demographic_model.dart';
import 'package:afiawellness/features/demographics/services/sahha_demographic_service.dart';
// import 'package:afiawellness/core/models/demographic.dart';
// Firebase removed: imports deleted
import 'package:afiawellness/core/services/session_refresh_service.dart';
import 'package:flutter/foundation.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
import 'features/sensors/viewmodel/webhook_provider.dart';
import 'core/services/local_notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  try {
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

  // ── Sahha account token app start pe refresh karo ──
  try {
    await SahhaService.refreshAccountToken();
  } catch (e) {
    if (kDebugMode) debugPrint('Initial token refresh failed: $e');
  }

  SupabaseService.auth.onAuthStateChange.listen((authState) {
    if (authState.session != null) {
      SessionRefreshService.start();
    } else {
      SessionRefreshService.stop();
    }

    // ── Har signin pe Sahha profile ensure karo (signup + signin dono) ──
    if (authState.event == AuthChangeEvent.signedIn &&
        authState.session != null) {
      _ensureSahhaProfileOnSignIn();
    }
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

/// Har signin pe call hoti hai — signup aur signin dono mein.
/// Check karta hai kya profile exist karta hai, nahi toh banata hai.
void _ensureSahhaProfileOnSignIn() {
  Future(() async {
    try {
      final user = SupabaseService.currentUser;
      if (user == null) return;

      // Minimal profile row ensure karo
      try {
        await SupabaseService.upsertProfile(id: user.id, email: user.email);
      } catch (e) {
        if (kDebugMode) debugPrint('Minimal profile upsert failed: $e');
      }

      // Sahha SDK configure karo
      try {
        await SahhaService.configure();
      } catch (e) {
        if (kDebugMode) debugPrint('SahhaService.configure failed: $e');
      }

      // Check karo kya sahha_profile_id already exist karta hai
      final profile = await SupabaseService.client
          .from('profiles')
          .select('sahha_profile_id, sahha_profile_token, sahha_refresh_token')
          .eq('id', user.id)
          .maybeSingle();

      final existingId = profile?['sahha_profile_id']?.toString();

      if (existingId != null && existingId.trim().isNotEmpty) {
        // Profile already hai — static ref set karo aur SDK authenticate karo
        SahhaService.sahhaProfileId = existingId;
        if (kDebugMode) debugPrint('✅ Sahha profile loaded: $existingId');

        final pt = profile?['sahha_profile_token']?.toString();
        final rt = profile?['sahha_refresh_token']?.toString();
        if (pt != null && pt.isNotEmpty) {
          try {
            await SahhaService.authenticateToken(
              profileToken: pt,
              refreshToken: rt ?? '',
            );
            
            // Enable sensors for existing profiles too
            try {
              await SahhaSensorsService.enableSensors([
                SahhaSensor.sleep,
                SahhaSensor.steps   ,
                SahhaSensor.heart_rate,
                SahhaSensor.exercise,
              ]);
              if (kDebugMode) debugPrint('🔔 Sensors re-enabled for existing profile');
              
              // Trigger analysis to activate profile and send data to Sahha
              await SahhaService.triggerAnalyze();
            } catch (e) {
              if (kDebugMode) debugPrint('Sensor enable failed (non-fatal): $e');
            }
          } catch (e) {
            if (kDebugMode) debugPrint('SDK re-auth failed (non-fatal): $e');
          }
        }
        return; // kaam ho gaya
      }

      // ── Profile nahi hai — naya banao ──
      if (kDebugMode) {
        debugPrint('🔄 Creating new Sahha profile for: ${user.id}');
      }

      // Use user's Supabase UUID directly as external ID (clean, unique identifier)
      final externalId = user.id;

      // Sahha API pe register karo
      final tokens = await SahhaService.registerProfile(externalId: externalId);

      final profileToken = tokens['profileToken']?.toString();
      final refreshToken = tokens['refreshToken']?.toString();

      if (profileToken == null || profileToken.isEmpty) {
        if (kDebugMode) debugPrint('❌ registerProfile returned no token');
        return;
      }

      // Supabase mein save karo
      await SupabaseService.upsertProfile(
        id: user.id,
        sahhaProfileId: externalId,
        sahhaProfileToken: profileToken,
        sahhaRefreshToken: refreshToken,
      );

      // Static ref set karo
      SahhaService.sahhaProfileId = externalId;

      // SDK authenticate karo
      try {
        await SahhaService.authenticateToken(
          profileToken: profileToken,
          refreshToken: refreshToken ?? '',
        );
        if (kDebugMode) debugPrint('✅ Sahha SDK authenticated');
        
        // Use comprehensive activation flow to enable sensors, analyze, and fetch data
        if (kDebugMode) debugPrint('🚀 Starting profile activation...');
        final activationResult = await SahhaService.activateProfileAndSync();
        
        if (kDebugMode) {
          debugPrint('📊 Activation Result:');
          debugPrint('   Authenticated: ${activationResult['authenticated']}');
          debugPrint('   Sensors: ${activationResult['sensorsEnabled']}');
          debugPrint('   Analyzed: ${activationResult['analyzed']}');
          debugPrint('   Data Fetched: ${activationResult['dataFetched']}');
          if (activationResult['dataCounts'] != null) {
            debugPrint('   Data Counts: ${activationResult['dataCounts']}');
          }
          if (activationResult['error'] != null) {
            debugPrint('   ⚠️ Error: ${activationResult['error']}');
          }
        }
        
      
        try {
          final demographic = Demographic(
            age: 25,
            gender: 'male',
            country: 'US',
          );
          await SahhaDemographicService.postDemographic(demographic);
          if (kDebugMode) debugPrint('📊 Demographics posted to activate profile');
          
          
          try {
            await SahhaSensorsService.openAppSettings();
            if (kDebugMode) debugPrint('📱 Sensor permissions requested');
          } catch (e) {
            if (kDebugMode) debugPrint('Permission dialog failed (non-fatal): $e');
          }
        } catch (e) {
          if (kDebugMode) debugPrint('Demographics post failed (non-fatal): $e');
        }
      } catch (e) {
        if (kDebugMode) debugPrint('SDK auth failed (non-fatal): $e');
      }

      if (kDebugMode) debugPrint('✅ Sahha profile created: $externalId');

      // Last 7 din ka data fetch karo background mein
      _fetchInitialSahhaData(externalId);
    } catch (e) {
      if (kDebugMode) debugPrint('_ensureSahhaProfileOnSignIn error: $e');
    }
  }).catchError((e) {
    if (kDebugMode) debugPrint('Sahha profile ensure error: $e');
  });
}

/// Signup ke baad last 7 din ka data fetch karo
void _fetchInitialSahhaData(String externalId) {
  Future(() async {
    try {
      final end = DateTime.now();
      final start = end.subtract(const Duration(days: 6));
      String fmt(DateTime dt) =>
          '${dt.year.toString().padLeft(4, '0')}-'
          '${dt.month.toString().padLeft(2, '0')}-'
          '${dt.day.toString().padLeft(2, '0')}';

      await SahhaService.fetchAndSaveAll(
        profileId: externalId,
        startDate: fmt(start),
        endDate: fmt(end),
      );
      if (kDebugMode) debugPrint('✅ Initial Sahha data fetched');
    } catch (e) {
      if (kDebugMode) debugPrint('Initial Sahha fetch failed (non-fatal): $e');
    }
  }).catchError((_) {});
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
    try {
      SahhaFlutter.configure(
            environment: SahhaEnvironment.sandbox,
            notificationSettings: {
              'icon': 'ic_notification',
              'title': 'Afia Wellness',
              'shortDescription': 'Syncing health data',
            },
          )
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
            ChangeNotifierProvider(create: (_) => WebhookProvider()),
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

                  () async {
                    try {
                      await homeProv.initialize();
                    } catch (e) {
                      if (kDebugMode) {
                        debugPrint('HomeProvider.initialize failed: $e');
                      }
                    }
                  }();

                  // Firebase Messaging removed — FCM setup skipped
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
