import 'package:afiawellness/features/auth/viewmodel/sahha_authentication_test_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sahha_flutter/sahha_flutter.dart';

class SahhaAuthenticationTestView extends StatefulWidget {
  const SahhaAuthenticationTestView({super.key});

  @override
  SahhaAuthenticationTestState createState() => SahhaAuthenticationTestState();
}

class SahhaAuthenticationTestState extends State<SahhaAuthenticationTestView> {
  late final SahhaAuthenticationTestViewModel _viewModel;
  late final TextEditingController appIdController;
  late final TextEditingController appSecretController;
  late final TextEditingController externalIdController;

  @override
  void initState() {
    super.initState();
    _viewModel = SahhaAuthenticationTestViewModel();
    appIdController = TextEditingController();
    appSecretController = TextEditingController();
    externalIdController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.loadPrefs().then((_) {
        appIdController.text = _viewModel.appId;
        appSecretController.text = _viewModel.appSecret;
        externalIdController.text = _viewModel.externalId;
      });
    });
  }

  @override
  void dispose() {
    appIdController.dispose();
    appSecretController.dispose();
    externalIdController.dispose();
    super.dispose();
  }

  Future<void> _checkAuthState() async {
    final success = await SahhaFlutter.isAuthenticated();
    if (!mounted) return;
    showAlertDialog(context, 'AUTHENTICATED', success.toString());
  }

  Future<void> _authenticate() async {
    final vm = _viewModel;

    if (vm.appId.isEmpty) {
      showAlertDialog(context, 'MISSING INFO', 'You need to input an APP ID');
      return;
    }
    if (vm.appSecret.isEmpty) {
      showAlertDialog(context, 'MISSING INFO', 'You need to input an APP SECRET');
      return;
    }
    if (vm.externalId.isEmpty) {
      showAlertDialog(context, 'MISSING INFO', 'You need to input an EXTERNAL ID');
      return;
    }

    final success = await SahhaFlutter.authenticate(
      appId: vm.appId,
      appSecret: vm.appSecret,
      externalId: vm.externalId,
    );

    if (!mounted) return;
    showAlertDialog(context, 'AUTHENTICATED', success.toString());
    await vm.savePrefs();
  }

  Future<void> _deauthenticate() async {
    final success = await SahhaFlutter.deauthenticate();
    if (!mounted) return;
    showAlertDialog(context, 'DEAUTHENTICATED', success.toString());

    final vm = _viewModel;
    vm.updateExternalId('');
    externalIdController.text = '';
    await vm.savePrefs();
  }

  void showAlertDialog(BuildContext context, String title, String message) {
    final alert = AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: <Widget>[
        TextButton(
          child: const Text('OK'),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ],
    );

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SahhaAuthenticationTestViewModel>.value(
      value: _viewModel,
      child: Consumer<SahhaAuthenticationTestViewModel>(
        builder: (context, vm, child) {
          return Scaffold(
          appBar: AppBar(
            title: const Text('Authentication Test'),
          ),
          body: Padding(
            padding: const EdgeInsets.all(40),
            child: Center(
              child: Column(
                children: <Widget>[
                  const Spacer(),
                  const Icon(
                    Icons.lock,
                    size: 64,
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: appIdController,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: const InputDecoration(labelText: 'APP ID'),
                    onChanged: (text) => vm.updateAppId(text),
                  ),
                  TextField(
                    controller: appSecretController,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: const InputDecoration(labelText: 'APP SECRET'),
                    onChanged: (text) => vm.updateAppSecret(text),
                  ),
                  TextField(
                    controller: externalIdController,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: const InputDecoration(labelText: 'EXTERNAL ID'),
                    onChanged: (text) => vm.updateExternalId(text),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(40),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 20),
                      textStyle: const TextStyle(fontSize: 16),
                    ),
                    onPressed: _authenticate,
                    child: const Text('AUTHENTICATE'),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(40),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 20),
                      textStyle: const TextStyle(fontSize: 16),
                    ),
                    onPressed: _deauthenticate,
                    child: const Text('DEAUTHENTICATE'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ));
  }
}

