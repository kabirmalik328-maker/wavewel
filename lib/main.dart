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

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  try {
    await SupabaseService.init().timeout(const Duration(seconds: 8));
  } catch (e) {
    debugPrint('Supabase init timeout/error: $e');
    SupabaseService.init();
  }

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ur'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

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
            ChangeNotifierProvider(create: (_) => BiometricProvider()),
            ChangeNotifierProvider(create: (_) => BiometricProvider()),
            ChangeNotifierProvider(create: (_) => AuthProvider()),
          ],
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            routerConfig: AppRouter.router,
            theme: ThemeData(fontFamily: 'Inter', useMaterial3: true),
          ),
        );
      },
    );
  }
}
