import 'package:flutter/material.dart';

import 'theme/app_theme.dart';

class AfiaApp extends StatelessWidget {
  final RouterConfig<Object> routerConfig;
  final Locale? locale;
  final Iterable<Locale> supportedLocales;
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  const AfiaApp({
    super.key,
    required this.routerConfig,
    this.locale,
    this.supportedLocales = const [Locale('en'), Locale('ar')],
    this.localizationsDelegates,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: routerConfig,
      locale: locale,
      supportedLocales: supportedLocales,
      localizationsDelegates: localizationsDelegates,
      theme: AppTheme.light(),
    );
  }
}
