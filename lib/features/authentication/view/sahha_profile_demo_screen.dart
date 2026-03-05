import 'package:flutter/material.dart';
import 'package:afiawellness/core/services/sahha_user_profile_service.dart';
import 'package:afiawellness/core/services/supabase_service.dart';

/// Sahha User Profile Management Demo Screen
/// 
/// Is screen mein sare Sahha authentication methods ka demo hai.
/// Ye screen development/testing ke liye hai - production mein ye methods
/// apne actual login/signup flow mein integrate karein.
class SahhaProfileDemoScreen extends StatefulWidget {
  const SahhaProfileDemoScreen({super.key});

  @override
  State<SahhaProfileDemoScreen> createState() => _SahhaProfileDemoScreenState();
}

class _SahhaProfileDemoScreenState extends State<SahhaProfileDemoScreen> {
  bool _isLoading = false;
  String _statusMessage = 'Ready';
  bool? _isAuthenticated;
  String? _profileToken;
  String? _currentExternalId;

  // External ID input controller
  final TextEditingController _externalIdController = TextEditingController(
    text: 'demo-user-123e4567-e89b-12d3-a456-426614174000',
  );

  @override
  void initState() {
    super.initState();
    _checkInitialStatus();
  }

  @override
  void dispose() {
    _externalIdController.dispose();
    super.dispose();
  }

  // ============================================================================
  // INITIAL STATUS CHECK
  // ============================================================================

  Future<void> _checkInitialStatus() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Checking authentication status...';
    });

    try {
      final isAuth = await SahhaUserProfileService.isAuthenticated();
      final token = await SahhaUserProfileService.getProfileToken();

      setState(() {
        _isAuthenticated = isAuth;
        _profileToken = token;
        _statusMessage = isAuth
            ? '✅ Already authenticated'
            : '❌ Not authenticated';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _statusMessage = '❌ Error: $e';
        _isLoading = false;
      });
    }
  }

  // ============================================================================
  // METHOD 1: AUTHENTICATE WITH SDK
  // ============================================================================

  Future<void> _authenticateWithSDK() async {
    final externalId = _externalIdController.text.trim();
    
    if (externalId.isEmpty) {
      _showMessage('❌ Please enter an External ID');
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = 'Authenticating with SDK...';
    });

    try {
      final success = await SahhaUserProfileService.authenticateWithSDK(
        externalId: externalId,
      );

      if (success) {
        setState(() {
          _currentExternalId = externalId;
          _statusMessage = '✅ Authenticated successfully!';
        });
        await _checkInitialStatus(); // Update status
      } else {
        setState(() {
          _statusMessage = '❌ Authentication failed';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = '❌ Error: $e';
        _isLoading = false;
      });
    }
  }

  // ============================================================================
  // METHOD 2: AUTHENTICATE CURRENT USER
  // ============================================================================

  Future<void> _authenticateCurrentUser() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Authenticating current Supabase user...';
    });

    try {
      final result = await SahhaUserProfileService.authenticateCurrentUser();

      if (result['success']) {
        setState(() {
          _currentExternalId = result['externalId'];
          _statusMessage = '✅ Current user authenticated!\nExternal ID: ${result['externalId']}';
        });
        await _checkInitialStatus();
      } else {
        setState(() {
          _statusMessage = '❌ Error: ${result['error']}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = '❌ Error: $e';
        _isLoading = false;
      });
    }
  }

  // ============================================================================
  // METHOD 3: CHECK AUTHENTICATION
  // ============================================================================

  Future<void> _checkAuthentication() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Checking authentication...';
    });

    try {
      final isAuth = await SahhaUserProfileService.isAuthenticated();

      setState(() {
        _isAuthenticated = isAuth;
        _statusMessage = isAuth
            ? '✅ User is authenticated'
            : '❌ User is not authenticated';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _statusMessage = '❌ Error: $e';
        _isLoading = false;
      });
    }
  }

  // ============================================================================
  // METHOD 4: GET PROFILE TOKEN
  // ============================================================================

  Future<void> _getProfileToken() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Getting profile token...';
    });

    try {
      final token = await SahhaUserProfileService.getProfileToken();

      setState(() {
        _profileToken = token;
        _statusMessage = token != null
            ? '✅ Profile token retrieved\n${token.substring(0, 50)}...'
            : '❌ No token available (user not authenticated)';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _statusMessage = '❌ Error: $e';
        _isLoading = false;
      });
    }
  }

  // ============================================================================
  // METHOD 5: DEAUTHENTICATE
  // ============================================================================

  Future<void> _deauthenticate() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Deauthenticating...';
    });

    try {
      final success = await SahhaUserProfileService.deauthenticate();

      if (success) {
        setState(() {
          _isAuthenticated = false;
          _profileToken = null;
          _currentExternalId = null;
          _statusMessage = '✅ Deauthenticated successfully!';
          _isLoading = false;
        });
      } else {
        setState(() {
          _statusMessage = '❌ Deauthentication failed';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = '❌ Error: $e';
        _isLoading = false;
      });
    }
  }

  // ============================================================================
  // METHOD 6: SWITCH USER
  // ============================================================================

  Future<void> _switchUser() async {
    final newExternalId = _externalIdController.text.trim();
    
    if (newExternalId.isEmpty) {
      _showMessage('❌ Please enter a new External ID');
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = 'Switching user...';
    });

    try {
      final result = await SahhaUserProfileService.switchUser(
        newExternalId: newExternalId,
      );

      if (result['success']) {
        setState(() {
          _currentExternalId = newExternalId;
          _statusMessage = '✅ Switched to new user!';
        });
        await _checkInitialStatus();
      } else {
        setState(() {
          _statusMessage = '❌ Error: ${result['error']}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = '❌ Error: $e';
        _isLoading = false;
      });
    }
  }

  // ============================================================================
  // UI HELPER METHODS
  // ============================================================================

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // ============================================================================
  // BUILD UI
  // ============================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sahha Profile Management'),
        backgroundColor: Colors.teal,
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(_statusMessage),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Status Card
                  _buildStatusCard(),
                  const SizedBox(height: 24),

                  // External ID Input
                  _buildExternalIdInput(),
                  const SizedBox(height: 24),

                  // Authentication Methods
                  Text(
                    'Authentication Methods',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),

                  // Method 1: Authenticate with SDK
                  _buildMethodButton(
                    title: '1. Authenticate with SDK',
                    description: 'Using External ID, App ID & App Secret',
                    onPressed: _authenticateWithSDK,
                    icon: Icons.lock_outline,
                    color: Colors.blue,
                  ),

                  // Method 2: Authenticate Current User
                  _buildMethodButton(
                    title: '2. Authenticate Current User',
                    description: 'Auto-generate External ID from Supabase user',
                    onPressed: _authenticateCurrentUser,
                    icon: Icons.person,
                    color: Colors.green,
                  ),

                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 24),

                  // Status Methods
                  Text(
                    'Status & Info Methods',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),

                  // Method 3: Check Authentication
                  _buildMethodButton(
                    title: '3. Check Authentication',
                    description: 'Check if user is authenticated',
                    onPressed: _checkAuthentication,
                    icon: Icons.check_circle_outline,
                    color: Colors.orange,
                  ),

                  // Method 4: Get Profile Token
                  _buildMethodButton(
                    title: '4. Get Profile Token',
                    description: 'Retrieve current user\'s token',
                    onPressed: _getProfileToken,
                    icon: Icons.vpn_key,
                    color: Colors.purple,
                  ),

                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 24),

                  // User Management
                  Text(
                    'User Management',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),

                  // Method 5: Deauthenticate
                  _buildMethodButton(
                    title: '5. Deauthenticate',
                    description: 'Logout current user',
                    onPressed: _deauthenticate,
                    icon: Icons.logout,
                    color: Colors.red,
                  ),

                  // Method 6: Switch User
                  _buildMethodButton(
                    title: '6. Switch User',
                    description: 'Logout current & login with new External ID',
                    onPressed: _switchUser,
                    icon: Icons.swap_horiz,
                    color: Colors.indigo,
                  ),
                ],
              ),
            ),
    );
  }

  // ============================================================================
  // UI WIDGETS
  // ============================================================================

  Widget _buildStatusCard() {
    final user = SupabaseService.currentUser;
    
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Current Status',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            
            // Supabase User
            _buildStatusRow(
              label: 'Supabase User',
              value: user != null ? '✅ Logged in' : '❌ Not logged in',
              valueColor: user != null ? Colors.green : Colors.red,
            ),
            
            // Authentication Status
            _buildStatusRow(
              label: 'Sahha Authenticated',
              value: _isAuthenticated == true ? '✅ Yes' : '❌ No',
              valueColor: _isAuthenticated == true ? Colors.green : Colors.red,
            ),
            
            // External ID
            if (_currentExternalId != null)
              _buildStatusRow(
                label: 'External ID',
                value: _currentExternalId!,
                valueColor: Colors.blue,
              ),
            
            // Profile Token
            _buildStatusRow(
              label: 'Profile Token',
              value: _profileToken != null ? '✅ Available' : '❌ Not available',
              valueColor: _profileToken != null ? Colors.green : Colors.red,
            ),
            
            const SizedBox(height: 12),
            
            // Status Message
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _statusMessage,
                style: const TextStyle(fontFamily: 'monospace'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusRow({
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: valueColor ?? Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExternalIdInput() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'External ID',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _externalIdController,
              decoration: InputDecoration(
                hintText: 'Enter unique External ID (UUID)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () {
                    setState(() {
                      _externalIdController.text =
                          'demo-${DateTime.now().millisecondsSinceEpoch}';
                    });
                  },
                  tooltip: 'Generate new ID',
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '⚠️ Use anonymous UUIDs only. Do NOT use email or username.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.orange[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMethodButton({
    required String title,
    required String description,
    required VoidCallback onPressed,
    required IconData icon,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
      ),
    );
  }
}
