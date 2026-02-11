import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_routes.dart';
import '../../../core/services/supabase_service.dart';

class AuthCallbackScreen extends StatefulWidget {
  const AuthCallbackScreen({super.key});

  @override
  State<AuthCallbackScreen> createState() => _AuthCallbackScreenState();
}

class _AuthCallbackScreenState extends State<AuthCallbackScreen> {
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _handle();
  }

  Future<void> _handle() async {
    // 1) Read tokens from callback url (reliable)
    try {
      final uri = GoRouterState.of(context).uri;
      await SupabaseService.client.auth.getSessionFromUrl(uri);
    } catch (_) {}

    // 2) Refresh session so currentUser is available immediately
    try {
      await SupabaseService.auth.refreshSession();
    } catch (_) {}

    if (!mounted) return;

    // 3) If user exists => HOME else SIGNIN
    final user = SupabaseService.auth.currentUser;
    context.go(user != null ? AppRoutes.home : AppRoutes.signin);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator(color: Colors.green)),
      ),
    );
  }
}
