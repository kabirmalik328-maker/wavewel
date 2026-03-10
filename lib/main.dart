import 'dart:async';

import 'package:afiawellness/core/components/app_page_transitions.dart';
import 'package:afiawellness/core/services/sahha_service.dart';
import 'package:afiawellness/core/services/sahha_sensors_service.dart';
// import 'package:afiawellness/core/models/demographic.dart';
// Firebase removed: imports deleted
import 'package:afiawellness/core/services/session_refresh_service.dart';
import 'package:flutter/foundation.dart';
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
  // Global error handling to prevent crashes
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      // Handle Flutter framework errors
      FlutterError.onError = (FlutterErrorDetails details) {
        FlutterError.presentError(details);
        if (kDebugMode) {
          debugPrint('Flutter Error: ${details.exception}');
          debugPrint('Stack trace: ${details.stack}');
        }
      };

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

      // Avoid SDK/token activity before login. Refresh only for authenticated users.
      if (SupabaseService.auth.currentUser != null) {
        unawaited(
          SahhaService.refreshAccountToken().catchError((e) {
            if (kDebugMode) debugPrint('Initial token refresh failed: $e');
            return false;
          }),
        );
      } else {
        if (kDebugMode) {
          debugPrint(
            'Skipping initial Sahha token refresh (no authenticated user)',
          );
        }
      }

      SupabaseService.auth.onAuthStateChange.listen((authState) {
        if (authState.session != null) {
          SessionRefreshService.start();
        } else {
          SessionRefreshService.stop();
        }

        // ── Har signin pe Sahha profile ensure karo — sirf confirmed email ya OAuth ──
        if (authState.event == AuthChangeEvent.signedIn &&
            authState.session != null) {
          final signingUser = authState.session?.user;
          // Skip if email is unconfirmed (prevents RLS 42501 during signup flow)
          if (signingUser?.emailConfirmedAt != null) {
            _ensureSahhaProfileOnSignIn();
          }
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
    },
    (error, stack) {
      // Catch async errors that aren't caught by FlutterError.onError
      if (kDebugMode) {
        debugPrint('Uncaught error: $error');
        debugPrint('Stack trace: $stack');
      }
    },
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

            if (kDebugMode) debugPrint('✅ SDK re-authenticated successfully');

            // Do not request permissions on app launch.
            // Only inspect status here; the home screen button should own the permission prompt.
            try {
              final perSensor = await SahhaSensorsService.getIndividualStatuses(
                SahhaSensorsService.trackedSensors,
              );
              if (kDebugMode) {
                debugPrint(
                  '📊 Existing profile sensor status: ${SahhaSensorsService.statusesForLog(perSensor)}',
                );
              }

              if (SahhaSensorsService.hasAnyEnabled(perSensor)) {
                if (kDebugMode)
                  debugPrint(
                    '🔄 Triggering analyze (sensor already enabled)...',
                  );
                await SahhaService.triggerAnalyze();
                if (kDebugMode) debugPrint('✅ Analyze triggered successfully');
              } else if (kDebugMode) {
                debugPrint(
                  'ℹ️ Sensors not enabled yet; waiting for home screen permission action.',
                );
              }
            } catch (e, st) {
              if (kDebugMode) {
                debugPrint('⚠️ Sensor status check failed (non-fatal): $e');
                debugPrintStack(stackTrace: st);
              }
            }
          } catch (e, st) {
            if (kDebugMode) {
              debugPrint('⚠️ SDK re-auth failed (non-fatal): $e');
              debugPrintStack(stackTrace: st);
            }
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

        // Do not request sensor permissions during signup/init.
        // The home screen button will prompt the user at the right moment.
        try {
          final perSensor = await SahhaSensorsService.getIndividualStatuses(
            SahhaSensorsService.trackedSensors,
          );
          if (kDebugMode) {
            debugPrint(
              '📊 New profile sensor status: ${SahhaSensorsService.statusesForLog(perSensor)}',
            );
          }
        } catch (e, st) {
          if (kDebugMode) {
            debugPrint('⚠️ Sensor status check warning (non-fatal): $e');
            debugPrintStack(stackTrace: st);
          }
        }

        // Trigger analysis so Sahha starts processing any collected data
        try {
          if (kDebugMode) debugPrint('🔄 Triggering initial analyze...');
          await SahhaService.triggerAnalyze();
          if (kDebugMode) debugPrint('✅ Initial analyze triggered');
        } catch (e, st) {
          if (kDebugMode) {
            debugPrint('⚠️ triggerAnalyze warning (non-fatal): $e');
            debugPrintStack(stackTrace: st);
          }
        }
      } catch (e, st) {
        if (kDebugMode) {
          debugPrint('⚠️ SDK auth failed (non-fatal): $e');
          debugPrintStack(stackTrace: st);
        }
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

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  bool _sensorCheckInProgress = false;
  BuildContext? _providerContext;
  bool _providersBootstrapped = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (kDebugMode) {
      debugPrint(
        'Sahha startup configure skipped; will configure after authenticated sign-in',
      );
    }
  }

  @override
  void dispose() {
    try {
      WidgetsBinding.instance.removeObserver(this);
    } catch (_) {}
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      // When user returns from app settings (after granting permissions),
      // attempt to fetch Sahha data and refresh webhook events so the
      // home screen shows newly-available device data.
      if (_sensorCheckInProgress) return;
      _sensorCheckInProgress = true;
      Future(() async {
        try {
          final user = SupabaseService.client.auth.currentUser;
          if (user == null) return;

          // Check sensor status; if enabled, trigger analyze + fetch
          try {
            final status = await SahhaSensorsService.checkSensorStatus(
              SahhaSensorsService.trackedSensors,
            );
            final perSensor = await SahhaSensorsService.getIndividualStatuses(
              SahhaSensorsService.trackedSensors,
            );
            final hasAnyEnabled = SahhaSensorsService.hasAnyEnabled(perSensor);

            if (kDebugMode) {
              debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
              debugPrint('📱 PERMISSION DEBUG: App Resumed');
              debugPrint('🔍 Sensor Status (combined): $status');
              debugPrint(
                '🔍 Sensor Status (per sensor): ${SahhaSensorsService.statusesForLog(perSensor)}',
              );
              debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
            }

            if (hasAnyEnabled) {
              try {
                if (kDebugMode) debugPrint('🎯 Triggering analyze...');
                final analyzed = await SahhaService.triggerAnalyze();
                if (kDebugMode) {
                  if (analyzed) {
                    debugPrint('✅ Analyze triggered');
                  } else {
                    debugPrint(
                      '⚠️ Analyze not triggered (profile may still need more sensor data)',
                    );
                  }
                }
              } catch (e) {
                if (kDebugMode) debugPrint('⚠️ Analyze failed: $e');
              }

              try {
                final end = DateTime.now();
                final start = end.subtract(const Duration(days: 6));
                String fmt(DateTime dt) =>
                    '${dt.year.toString().padLeft(4, '0')}-'
                    '${dt.month.toString().padLeft(2, '0')}-'
                    '${dt.day.toString().padLeft(2, '0')}';

                if (kDebugMode)
                  debugPrint(
                    '🔄 Fetching Sahha data: ${fmt(start)} → ${fmt(end)}',
                  );
                final counts = await SahhaService.fetchAndSaveAll(
                  startDate: fmt(start),
                  endDate: fmt(end),
                );
                if (kDebugMode) {
                  debugPrint('✅ Fetch complete:');
                  debugPrint('   📊 Scores: ${counts['score'] ?? 0}');
                  debugPrint('   🧬 Biomarkers: ${counts['biomarker'] ?? 0}');
                  debugPrint('   📈 Trends: ${counts['trend'] ?? 0}');
                  debugPrint('   🔄 Comparisons: ${counts['comparison'] ?? 0}');
                  debugPrint('   🎯 Archetypes: ${counts['archetype'] ?? 0}');
                }
              } catch (e) {
                if (kDebugMode) debugPrint('⚠️ Fetch failed: $e');
              }
            } else {
              if (kDebugMode) {
                debugPrint(
                  '⏸️ Sensors NOT enabled yet - combined status: $status',
                );
              }
            }
          } catch (e) {
            if (kDebugMode) debugPrint('⚠️ Sensor check on resume failed: $e');
          }

          // Refresh webhook events and home data
          if (_providerContext != null && _providerContext!.mounted) {
            try {
              final webhookProv = Provider.of<WebhookProvider>(
                _providerContext!,
                listen: false,
              );
              if (kDebugMode) debugPrint('🔄 Fetching webhook events...');
              await webhookProv.fetchWebhookEvents(user.id);
              if (kDebugMode) {
                debugPrint('📨 Webhook events loaded:');
                debugPrint('   Scores: ${webhookProv.scoreEvents.length}');
                debugPrint(
                  '   Biomarkers: ${webhookProv.biomarkerEvents.length}',
                );
                debugPrint(
                  '   Archetypes: ${webhookProv.archetypeEvents.length}',
                );
                debugPrint('   DataLogs: ${webhookProv.dataLogEvents.length}');
              }
            } catch (e) {
              if (kDebugMode) debugPrint('⚠️ Webhook fetch failed: $e');
            }

            try {
              final homeProv = Provider.of<HomeProvider>(
                _providerContext!,
                listen: false,
              );
              if (kDebugMode) debugPrint('🔄 Refreshing home screen data...');
              await homeProv.refreshData();
              if (kDebugMode) {
                debugPrint('✅ Home data refreshed:');
                debugPrint('   Health Score: ${homeProv.healthScore}');
                debugPrint('   Metrics: ${homeProv.activityMetrics.length}');
                debugPrint('   Family: ${homeProv.familyMembers.length}');
              }
            } catch (e) {
              if (kDebugMode) debugPrint('⚠️ Home refresh failed: $e');
            }
          }
        } catch (e) {
          if (kDebugMode) debugPrint('App resumed handler failed: $e');
        } finally {
          _sensorCheckInProgress = false;
        }
      });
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
              // Save builder context for lifecycle observer to access providers
              _providerContext = ctx;

              if (!_providersBootstrapped) {
                _providersBootstrapped = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted || !ctx.mounted) return;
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
              }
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
