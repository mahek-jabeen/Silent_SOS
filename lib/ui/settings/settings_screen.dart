import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../widgets/custom_app_bar.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isDarkMode = false;
  bool _isLoading = false;

  // Profile fields
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  // Notification preferences
  bool _emergencyAlerts = true;
  bool _locationAlerts = true;
  bool _volunteerAlerts = true;
  bool _newsUpdates = false;

  // Permission toggles
  bool _locationPermission = true;
  bool _smsPermission = true;
  bool _phonePermission = true;
  bool _notificationPermission = true;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    // TODO: Load from Firebase/SharedPreferences
    _nameController.text = 'John Doe';
    _phoneController.text = '+1 (555) 123-4567';
    _emailController.text = 'john.doe@example.com';
  }

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  Future<void> _updateProfile() async {
    if (_nameController.text.trim().isEmpty) {
      _showErrorSnackBar('Name is required');
      return;
    }

    if (_emailController.text.trim().isEmpty) {
      _showErrorSnackBar('Email is required');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      // TODO: Update profile in Firebase
      // await FirebaseService.updateProfile({
      //   'name': _nameController.text.trim(),
      //   'phone': _phoneController.text.trim(),
      //   'email': _emailController.text.trim(),
      // });

      if (mounted) {
        _showSuccessSnackBar('Profile updated successfully');
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Error updating profile: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _saveNotificationPreferences() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Simulate API call
      await Future.delayed(const Duration(milliseconds: 500));

      // TODO: Save notification preferences to Firebase/SharedPreferences
      // await NotificationService.updatePreferences({
      //   'emergencyAlerts': _emergencyAlerts,
      //   'locationAlerts': _locationAlerts,
      //   'volunteerAlerts': _volunteerAlerts,
      //   'newsUpdates': _newsUpdates,
      // });

      if (mounted) {
        _showSuccessSnackBar('Notification preferences saved');
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Error saving preferences: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _requestLocationPermission() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // TODO: Request actual location permission
      // final status = await Permission.location.request();

      // Simulate permission request
      await Future.delayed(const Duration(seconds: 1));

      if (mounted) {
        setState(() {
          _locationPermission = true;
        });
        _showSuccessSnackBar('Location permission granted');
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Error requesting location permission: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _requestSMSPermission() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // TODO: Request actual SMS permission
      // final status = await Permission.sms.request();

      // Simulate permission request
      await Future.delayed(const Duration(seconds: 1));

      if (mounted) {
        setState(() {
          _smsPermission = true;
        });
        _showSuccessSnackBar('SMS permission granted');
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Error requesting SMS permission: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _requestPhonePermission() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // TODO: Request actual phone permission
      // final status = await Permission.phone.request();

      // Simulate permission request
      await Future.delayed(const Duration(seconds: 1));

      if (mounted) {
        setState(() {
          _phonePermission = true;
        });
        _showSuccessSnackBar('Phone permission granted');
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Error requesting phone permission: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _requestNotificationPermission() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // TODO: Request actual notification permission
      // final status = await Permission.notification.request();

      // Simulate permission request
      await Future.delayed(const Duration(seconds: 1));

      if (mounted) {
        setState(() {
          _notificationPermission = true;
        });
        _showSuccessSnackBar('Notification permission granted');
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Error requesting notification permission: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pushReplacementNamed(context, '/login');
              _showSuccessSnackBar('Logged out successfully');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryRed,
              foregroundColor: AppColors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.primaryRed,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.successGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _isDarkMode ? AppThemeV2.dark() : AppThemeV2.light(),
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'Settings',
          isDarkMode: _isDarkMode,
          onThemeToggle: _toggleTheme,
        ),
        body: Container(
          decoration: BoxDecoration(
            color: _isDarkMode ? AppColors.darkGrey : AppColors.white,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile Section
                _buildSectionHeader('👤 Profile'),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Full Name',
                            prefixIcon: Icon(Icons.person_outline),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Phone Number',
                            prefixIcon: Icon(Icons.phone_outlined),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email Address',
                            prefixIcon: Icon(Icons.email_outlined),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isLoading ? null : _updateProfile,
                            icon: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          AppColors.white),
                                    ),
                                  )
                                : const Icon(Icons.save),
                            label: Text(
                                _isLoading ? 'Updating...' : 'Update Profile'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryBlue,
                              foregroundColor: AppColors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Notification Preferences Section
                _buildSectionHeader('🔔 Notification Preferences'),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildSwitchTile(
                          title: 'Emergency Alerts',
                          subtitle: 'Receive alerts for emergency situations',
                          value: _emergencyAlerts,
                          onChanged: (value) =>
                              setState(() => _emergencyAlerts = value),
                        ),
                        const Divider(),
                        _buildSwitchTile(
                          title: 'Location Alerts',
                          subtitle:
                              'Get notified about location-based emergencies',
                          value: _locationAlerts,
                          onChanged: (value) =>
                              setState(() => _locationAlerts = value),
                        ),
                        const Divider(),
                        _buildSwitchTile(
                          title: 'Volunteer Alerts',
                          subtitle: 'Notifications about nearby volunteers',
                          value: _volunteerAlerts,
                          onChanged: (value) =>
                              setState(() => _volunteerAlerts = value),
                        ),
                        const Divider(),
                        _buildSwitchTile(
                          title: 'News Updates',
                          subtitle: 'General app updates and news',
                          value: _newsUpdates,
                          onChanged: (value) =>
                              setState(() => _newsUpdates = value),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isLoading
                                ? null
                                : _saveNotificationPreferences,
                            icon: const Icon(Icons.save),
                            label: const Text('Save Preferences'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryBlue,
                              foregroundColor: AppColors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Permissions Section
                _buildSectionHeader('🔐 Permissions'),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildPermissionTile(
                          title: 'Location Permission',
                          subtitle: 'Required for emergency location sharing',
                          icon: Icons.location_on,
                          isGranted: _locationPermission,
                          onRequest: _requestLocationPermission,
                        ),
                        const Divider(),
                        _buildPermissionTile(
                          title: 'SMS Permission',
                          subtitle: 'Send emergency SMS to contacts',
                          icon: Icons.sms,
                          isGranted: _smsPermission,
                          onRequest: _requestSMSPermission,
                        ),
                        const Divider(),
                        _buildPermissionTile(
                          title: 'Phone Permission',
                          subtitle: 'Make emergency calls',
                          icon: Icons.phone,
                          isGranted: _phonePermission,
                          onRequest: _requestPhonePermission,
                        ),
                        const Divider(),
                        _buildPermissionTile(
                          title: 'Notification Permission',
                          subtitle: 'Receive push notifications',
                          icon: Icons.notifications,
                          isGranted: _notificationPermission,
                          onRequest: _requestNotificationPermission,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Logout Section
                _buildSectionHeader('🚪 Account'),
                Card(
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _logout,
                      icon: const Icon(Icons.logout),
                      label: const Text('Logout'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryRed,
                        foregroundColor: AppColors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.primaryBlue,
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
      activeThumbColor: AppColors.primaryBlue,
    );
  }

  Widget _buildPermissionTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isGranted,
    required VoidCallback onRequest,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isGranted ? AppColors.successGreen : AppColors.primaryRed,
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(subtitle),
      trailing: isGranted
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.successGreen,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'GRANTED',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : ElevatedButton(
              onPressed: _isLoading ? null : onRequest,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: AppColors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(AppColors.white),
                      ),
                    )
                  : const Text('Grant'),
            ),
    );
  }
}
