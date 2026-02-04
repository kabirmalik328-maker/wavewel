import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:afiawellness/features/authentication/view/auth/login.dart';
import 'package:afiawellness/features/authentication/view/auth/signup.dart';
import 'package:afiawellness/features/authentication/viewmodel/signupviewmodel.dart';
import 'features/authentication/viewmodel/auth_view_model.dart';
import 'features/authentication/view/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  // await SupabaseService.init();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ur')],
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
 designSize: const Size(375, 812),  minTextAdapt: true, splitScreenMode: true,
      
      
        builder: (context,child) {
          return MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => AuthViewModel()),
               ChangeNotifierProvider(
            create: (_) => Signupviewmodel(),)
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              home: Login(),
            ),
          );
        }
      
    );
  }
}