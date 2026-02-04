import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../core/localization/locale_keys.g.dart';
import '../../../core/components/app_button.dart';
import '../viewmodel/auth_view_model.dart';
import 'widgets/auth_text_field.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final email = TextEditingController();
  final password = TextEditingController();

  @override
  Widget build(BuildContext context) {
    // final vm = context.watch<AuthViewModel>();

    return Scaffold(
      appBar: AppBar(title: Text(LocaleKeys.login.tr())),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            AuthTextField(controller: email, label: LocaleKeys.email.tr()),
            AuthTextField(controller: password, label: LocaleKeys.password.tr(), obscure: true),
            // if (vm.isLoading) const CircularProgressIndicator(),
            AppButton(
              title: LocaleKeys.login.tr(),
              // onTap: () => vm.login(email.text, password.text),
            )
          ],
        ),
      ),
    );
  }
}