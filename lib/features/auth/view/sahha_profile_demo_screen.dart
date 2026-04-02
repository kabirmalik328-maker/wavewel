import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodel/sahha_profile_demo_viewmodel.dart';

class SahhaProfileDemoScreen extends StatefulWidget {
  const SahhaProfileDemoScreen({super.key});

  @override
  State<SahhaProfileDemoScreen> createState() => _SahhaProfileDemoScreenState();
}

class _SahhaProfileDemoScreenState extends State<SahhaProfileDemoScreen> {
  late final TextEditingController _externalIdController;
  late final SahhaProfileDemoViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _externalIdController = TextEditingController(
      text: 'demo-user-123e4567-e89b-12d3-a456-426614174000',
    );
    _viewModel = SahhaProfileDemoViewModel();
    _viewModel.checkInitialStatus();
  }

  @override
  void dispose() {
    _externalIdController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SahhaProfileDemoViewModel>.value(
      value: _viewModel,
      child: Consumer<SahhaProfileDemoViewModel>(
        builder: (context, viewModel, child) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Sahha Profile Demo'),
            ),
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _externalIdController,
                      decoration: const InputDecoration(
                        labelText: 'External ID',
                        hintText: 'Enter external id',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        ElevatedButton(
                          onPressed: viewModel.isLoading
                              ? null
                              : () => viewModel.authenticateWithSDK(_externalIdController.text.trim()),
                          child: const Text('Auth with SDK'),
                        ),
                        ElevatedButton(
                          onPressed: viewModel.isLoading
                              ? null
                              : viewModel.authenticateCurrentUser,
                          child: const Text('Auth current'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        ElevatedButton(
                          onPressed: viewModel.isLoading ? null : viewModel.checkAuthentication,
                          child: const Text('Check Auth'),
                        ),
                        ElevatedButton(
                          onPressed: viewModel.isLoading ? null : viewModel.getProfileToken,
                          child: const Text('Get Token'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        ElevatedButton(
                          onPressed: viewModel.isLoading ? null : viewModel.deauthenticate,
                          child: const Text('Deauth'),
                        ),
                        ElevatedButton(
                          onPressed: viewModel.isLoading
                              ? null
                              : () => viewModel.switchUser(_externalIdController.text.trim()),
                          child: const Text('Switch User'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (viewModel.isLoading)
                      const Center(child: CircularProgressIndicator()),
                    const SizedBox(height: 16),
                    Text('Status: ${viewModel.statusMessage}'),
                    const SizedBox(height: 8),
                    Text('Authenticated: ${viewModel.isAuthenticated ?? 'unknown'}'),
                    const SizedBox(height: 8),
                    Text('Current External ID: ${viewModel.currentExternalId ?? 'none'}'),
                    const SizedBox(height: 8),
                    Text('Profile Token: ${viewModel.profileToken ?? 'none'}'),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
