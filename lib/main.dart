import 'dart:async';

import 'package:afiawellness/features/dashboard/view/menu_drawer/repository/menu_repository.dart';
import 'package:afiawellness/features/dashboard/view/wearables/repository/wearables_repository.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/viewmodel/home_state_viewmodel.dart';
import 'package:afiawellness/features/dashboard/view/menu_drawer/viewmodel/menu_viewmodel.dart';
import 'package:afiawellness/features/dashboard/view/wearables/viewmodel/wearables_viewmodel.dart';
import 'package:afiawellness/features/dashboard/view/webhooks/viewmodel/webhook_viewmodel.dart';
import 'package:afiawellness/shared/components/app_page_transitions.dart';
import 'package:afiawellness/shared/services/local_notification_service.dart';
import 'package:afiawellness/shared/services/sahha_sensors_service.dart';
import 'package:afiawellness/shared/services/sahha_service.dart';
import 'package:afiawellness/shared/services/session_refresh_service.dart';
import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:afiawellness/app/routes/app_router.dart';
import 'package:afiawellness/app/routes/app_routes.dart';
import 'package:afiawellness/features/auth/viewmodel/auth_provider.dart';
import 'package:afiawellness/features/auth/viewmodel/language_provider.dart';
import 'package:afiawellness/features/auth/viewmodel/onboarding_provider.dart';
import 'package:afiawellness/features/auth/viewmodel/email_verification_provider.dart';
import 'package:afiawellness/features/auth/viewmodel/biometric_provider.dart';
import 'package:afiawellness/features/auth/viewmodel/splash_provider.dart';
import 'package:afiawellness/features/auth/viewmodel/loading_provider.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/repository/home_repository.dart';
import 'package:afiawellness/features/notifications/repository/notification_repository.dart';
import 'package:afiawellness/features/notifications/viewmodel/notification_viewmodel.dart';
import 'package:afiawellness/core/utils/shared_prefs_migration_helper.dart';
import 'package:afiawellness/core/utils/wearable_setup_helper.dart';

import 'package:afiawellness/features/settings/repository/settings_repository.dart';
import 'package:afiawellness/features/settings/viewmodel/settings_viewmodel.dart';
import 'package:afiawellness/features/profile/repository/profile_repository.dart';
import 'package:afiawellness/features/profile/viewmodel/profile_viewmodel.dart';

void main() async {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);

      FlutterError.onError = (FlutterErrorDetails details) {
        FlutterError.presentError(details);
        if (kDebugMode) {
          debugPrint('Flutter Error: ${details.exception}');
          debugPrint('Stack trace: ${details.stack}');
        }
      };

      await EasyLocalization.ensureInitialized();
      await SharedPrefsMigrationHelper.runMigrationsOnStartup();

      final supabaseInitFuture = SupabaseService.init();
      try {
        await supabaseInitFuture.timeout(const Duration(seconds: 8));
      } on TimeoutException catch (e) {
        if (kDebugMode) {
          debugPrint('Supabase init timed out, waiting for completion: $e');
        }
        await supabaseInitFuture;
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Supabase init failed: $e');
        }
        rethrow;
      }

      try {
        await LocalNotificationService.init();
      } catch (e) {
        debugPrint('LocalNotificationService init failed: $e');
      }

      if (SupabaseService.auth.currentUser != null) {
        unawaited(
          SahhaDataService.refreshAccountToken().catchError((e) {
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

        if (authState.event == AuthChangeEvent.signedIn &&
            authState.session != null) {
          final signingUser = authState.session?.user;

          if (signingUser?.emailConfirmedAt != null) {
            _ensureSahhaProfileOnSignIn();
          }
        }
      });

      if (SupabaseService.auth.currentSession != null) {
        SessionRefreshService.start();
      }

      runApp(
        EasyLocalization(
          supportedLocales: const [Locale('en'), Locale('ar')],
          path: 'assets/translations',
          startLocale: const Locale('en'),
          fallbackLocale: const Locale('en'),
          child: const MyApp(),
        ),
      );
    },
    (error, stack) {
      if (kDebugMode) {
        debugPrint('Uncaught error: $error');
        debugPrint('Stack trace: $stack');
      }
    },
  );
}

void _ensureSahhaProfileOnSignIn() {
  Future(() async {
    try {
      final user = SupabaseService.currentUser;
      if (user == null) return;
      final setupComplete = await WearableSetupHelper.isSetupComplete(
        user.id,
        allowNativePermissionCheck: false,
      );

      try {
        await SupabaseService.upsertProfile(id: user.id, email: user.email);
      } catch (e) {
        if (kDebugMode) debugPrint('Minimal profile upsert failed: $e');
      }

      try {
        await SahhaDataService.configure();
      } catch (e) {
        if (kDebugMode) debugPrint('SahhaDataService.configure failed: $e');
      }

      final profile = await SupabaseService.client
          .from('profiles')
          .select('sahha_profile_id, sahha_profile_token, sahha_refresh_token')
          .eq('id', user.id)
          .maybeSingle();

      final existingId = profile?['sahha_profile_id']?.toString();

      if (existingId != null && existingId.trim().isNotEmpty) {
        SahhaDataService.sahhaProfileId = existingId;
        if (kDebugMode) debugPrint('✅ Sahha profile loaded: $existingId');

        final pt = profile?['sahha_profile_token']?.toString();
        final rt = profile?['sahha_refresh_token']?.toString();
        if (pt != null && pt.isNotEmpty) {
          try {
            await SahhaDataService.authenticateToken(
              profileToken: pt,
              refreshToken: rt ?? '',
            );

            if (!setupComplete) {
              if (kDebugMode) {
                debugPrint(
                  'Skipping Sahha sensor checks until wearable setup is completed.',
                );
              }
              return;
            }

            if (kDebugMode) debugPrint('✅ SDK re-authenticated successfully');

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
                if (kDebugMode) {
                  debugPrint(
                    '🔄 Triggering analyze (sensor already enabled)...',
                  );
                }
                await SahhaDataService.triggerAnalyze();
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
        return;
      }

      if (kDebugMode) {
        debugPrint('🔄 Creating new Sahha profile for: ${user.id}');
      }

      // Generate a unique externalId for each user using their Supabase user ID
      // This ensures each user gets their own unique Sahha profile
      final externalId = 'user_${user.id}';

      if (kDebugMode) {
        debugPrint('📋 External ID being used: $externalId');
      }

      final tokens = await SahhaDataService.registerProfile(
        externalId: externalId,
      );

      final profileToken = tokens['profileToken']?.toString();
      final refreshToken = tokens['refreshToken']?.toString();

      if (profileToken == null || profileToken.isEmpty) {
        if (kDebugMode) debugPrint('❌ registerProfile returned no token');
        return;
      }

      // First ensure the profile row exists, then update with Sahha info
      await SupabaseService.upsertProfile(
        id: user.id,
        fullName: '',
        email: user.email ?? '',
      );

      // Then update with Sahha profile info
      await SupabaseService.upsertProfile(
        id: user.id,
        sahhaProfileId: externalId,
        sahhaProfileToken: profileToken,
        sahhaRefreshToken: refreshToken,
      );

      if (kDebugMode) {
        debugPrint('✅ Sahha profile saved: $externalId for user ${user.id}');
      }

      SahhaDataService.sahhaProfileId = externalId;

      try {
        await SahhaDataService.authenticateToken(
          profileToken: profileToken,
          refreshToken: refreshToken ?? '',
        );
        if (!setupComplete) {
          if (kDebugMode) {
            debugPrint(
              'Deferring Sahha sensor/analyze startup until wearable setup is completed.',
            );
          }
          return;
        }
        if (kDebugMode) debugPrint('✅ Sahha SDK authenticated');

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

        try {
          if (kDebugMode) debugPrint('🔄 Triggering initial analyze...');
          await SahhaDataService.triggerAnalyze();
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

      _fetchInitialSahhaData(externalId);
    } catch (e) {
      if (kDebugMode) debugPrint('_ensureSahhaProfileOnSignIn error: $e');
    }
  }).catchError((e) {
    if (kDebugMode) debugPrint('Sahha profile ensure error: $e');
  });
}

void _fetchInitialSahhaData(String externalId) {
  Future(() async {
    try {
      final end = DateTime.now();
      final start = end.subtract(const Duration(days: 6));
      String fmt(DateTime dt) =>
          '${dt.year.toString().padLeft(4, '0')}-'
          '${dt.month.toString().padLeft(2, '0')}-'
          '${dt.day.toString().padLeft(2, '0')}';

      await SahhaDataService.fetchAndSaveAll(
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
  HomeProvider? _homeProvider;
  WebhookProvider? _webhookProvider;
  NotificationViewModel? _notificationViewModel;
  bool _providersBootstrapped = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    LocalNotificationService.setTapHandler((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final currentUser =
            SupabaseService.currentUser ?? SupabaseService.auth.currentSession?.user;
        if (currentUser == null) {
          AppRouter.router.go(AppRoutes.signin);
          return;
        }

        AppRouter.router.go(AppRoutes.notifications);
      });
    });

    // Initialize Sahha SDK early to match demo app implementation
    SahhaDataService.configure()
        .then((success) {
          if (kDebugMode) {
            debugPrint('Sahha SDK early configure result: $success');
          }
        })
        .catchError((e) {
          if (kDebugMode) debugPrint('Sahha SDK early configure error: $e');
        });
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
      if (_sensorCheckInProgress) return;
      _sensorCheckInProgress = true;
      Future(() async {
        try {
          final user = SupabaseService.client.auth.currentUser;
          if (user == null) return;
          final setupComplete = await WearableSetupHelper.isSetupComplete(
            user.id,
            allowNativePermissionCheck: false,
          );
          if (!setupComplete) {
            if (kDebugMode) {
              debugPrint(
                'Skipping resumed health sync until wearable setup is completed.',
              );
            }
            return;
          }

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
                final analyzed = await SahhaDataService.triggerAnalyze();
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

                if (kDebugMode) {
                  debugPrint(
                    '🔄 Fetching Sahha data: ${fmt(start)} → ${fmt(end)}',
                  );
                }
                final counts = await SahhaDataService.fetchAndSaveAll(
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

          final webhookProv = _webhookProvider;
          if (webhookProv != null) {
            try {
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
          }

          final homeProv = _homeProvider;
          if (homeProv != null && !homeProv.isDisposed) {
            try {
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
            Provider(create: (_) => HomeRepository()),
            ChangeNotifierProvider<HomeProvider>(
              create: (context) =>
                  HomeProvider(repository: context.read<HomeRepository>()),
            ),
            Provider(create: (_) => NotificationRepository()),
            ChangeNotifierProvider(
              create: (context) {
                final homeProv = context.read<HomeProvider>();
                final notifVm = NotificationViewModel(
                  repository: context.read<NotificationRepository>(),
                );
                // Set up callback to refresh family members after accepting
                notifVm.onFamilyMemberAccepted = () {
                  // Use post frame callback to ensure context is ready
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (homeProv.isDisposed) return;
                    try {
                      homeProv.loadFamilyMembers();
                    } catch (e) {
                      debugPrint('Error refreshing family members: $e');
                    }
                  });
                };
                // Set up callback when someone accepts MY request (to refresh my family circle)
                notifVm.onMyRequestAccepted = () {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (homeProv.isDisposed) return;
                    try {
                      homeProv.loadFamilyMembers();
                    } catch (e) {
                      debugPrint(
                        'Error refreshing family members on request accepted: $e',
                      );
                    }
                  });
                };
                return notifVm;
              },
            ),
            Provider(create: (_) => MenuRepository()),
            ChangeNotifierProvider(
              create: (context) =>
                  MenuViewModel(repository: context.read<MenuRepository>()),
            ),
            Provider(create: (_) => SettingsRepository()),
            ChangeNotifierProvider(
              create: (context) => SettingsViewModel(
                repository: context.read<SettingsRepository>(),
              ),
            ),
            Provider(create: (_) => ProfileRepository()),
            ChangeNotifierProvider(
              create: (context) => ProfileViewModel(
                repository: context.read<ProfileRepository>(),
              ),
            ),
            Provider(create: (_) => WearablesRepository()),
            ChangeNotifierProvider(
              create: (context) => WearablesViewModel(
                repository: context.read<WearablesRepository>(),
              ),
            ),
            ChangeNotifierProvider(create: (_) => WebhookProvider()),
          ],
          child: Builder(
            builder: (ctx) {
              _homeProvider = ctx.read<HomeProvider>();
              _webhookProvider = ctx.read<WebhookProvider>();
              _notificationViewModel = ctx.read<NotificationViewModel>();

              if (!_providersBootstrapped) {
                _providersBootstrapped = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted || !ctx.mounted) return;
                  try {
                    final homeProv = _homeProvider;
                    final notifProv = _notificationViewModel;
                    if (homeProv == null || notifProv == null) return;
                    if (homeProv.isDisposed) return;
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
                builder: (context, child) {
                  final mediaQuery = MediaQuery.of(context);
                  final clampedTextScaler = mediaQuery.textScaler.clamp(
                    minScaleFactor: 1.0,
                    maxScaleFactor: 1.18,
                  );

                  return MediaQuery(
                    data: mediaQuery.copyWith(textScaler: clampedTextScaler),
                    child: child ?? const SizedBox.shrink(),
                  );
                },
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
