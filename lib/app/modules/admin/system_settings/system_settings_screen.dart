import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../config/app_theme.dart';

class SystemSettingsScreen extends StatefulWidget {
  const SystemSettingsScreen({super.key});

  @override
  State<SystemSettingsScreen> createState() => _SystemSettingsScreenState();
}

class _SystemSettingsScreenState extends State<SystemSettingsScreen> {
  bool maintenanceMode = false;
  bool emailNotifications = true;
  bool smsNotifications = false;
  bool autoApproveRegistrations = false;
  bool requireEmailVerification = true;
  bool twoFactorAuth = false;
  
  int sessionTimeout = 30;
  int maxLoginAttempts = 5;
  
  final TextEditingController systemNameController = 
      TextEditingController(text: 'BUITEMS Medical AI');
  final TextEditingController emailController = 
      TextEditingController(text: 'admin@buitms.edu.pk');
  final TextEditingController supportEmailController = 
      TextEditingController(text: 'support@buitms.edu.pk');

  void _saveSettings() {
    Get.snackbar(
      'Success',
      'System settings saved successfully',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  void _clearCache() {
    Get.dialog(
      AlertDialog(
        title: const Text('Clear Cache'),
        content: const Text(
          'This will clear all cached data. This action cannot be undone. Continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.snackbar(
                'Success',
                'Cache cleared successfully',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.green,
                colorText: Colors.white,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _backupDatabase() {
    Get.snackbar(
      'Backup Started',
      'Database backup in progress...',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.blue,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void dispose() {
    systemNameController.dispose();
    emailController.dispose();
    supportEmailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('System Settings'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveSettings,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // General Settings
          _buildSectionHeader('General Settings'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: systemNameController,
                    decoration: const InputDecoration(
                      labelText: 'System Name',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.business),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: 'Admin Email',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.email),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: supportEmailController,
                    decoration: const InputDecoration(
                      labelText: 'Support Email',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.support_agent),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Security Settings
          _buildSectionHeader('Security Settings'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Require Email Verification'),
                  subtitle: const Text('Users must verify email before login'),
                  value: requireEmailVerification,
                  onChanged: (value) {
                    setState(() => requireEmailVerification = value);
                  },
                  activeColor: AppTheme.primary,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Two-Factor Authentication'),
                  subtitle: const Text('Enable 2FA for admin accounts'),
                  value: twoFactorAuth,
                  onChanged: (value) {
                    setState(() => twoFactorAuth = value);
                  },
                  activeColor: AppTheme.primary,
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Session Timeout'),
                  subtitle: Text('$sessionTimeout minutes'),
                  trailing: SizedBox(
                    width: 100,
                    child: DropdownButton<int>(
                      value: sessionTimeout,
                      isExpanded: true,
                      items: [15, 30, 60, 120]
                          .map((min) => DropdownMenuItem(
                                value: min,
                                child: Text('$min min'),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setState(() => sessionTimeout = value!);
                      },
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Max Login Attempts'),
                  subtitle: Text('$maxLoginAttempts attempts before lockout'),
                  trailing: SizedBox(
                    width: 100,
                    child: DropdownButton<int>(
                      value: maxLoginAttempts,
                      isExpanded: true,
                      items: [3, 5, 10]
                          .map((num) => DropdownMenuItem(
                                value: num,
                                child: Text('$num'),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setState(() => maxLoginAttempts = value!);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Notification Settings
          _buildSectionHeader('Notification Settings'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Email Notifications'),
                  subtitle: const Text('Send email notifications to users'),
                  value: emailNotifications,
                  onChanged: (value) {
                    setState(() => emailNotifications = value);
                  },
                  activeColor: AppTheme.primary,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('SMS Notifications'),
                  subtitle: const Text('Send SMS notifications to users'),
                  value: smsNotifications,
                  onChanged: (value) {
                    setState(() => smsNotifications = value);
                  },
                  activeColor: AppTheme.primary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Registration Settings
          _buildSectionHeader('Registration Settings'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Auto-Approve Registrations'),
                  subtitle: const Text('Automatically approve new user registrations'),
                  value: autoApproveRegistrations,
                  onChanged: (value) {
                    setState(() => autoApproveRegistrations = value);
                  },
                  activeColor: AppTheme.primary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // System Maintenance
          _buildSectionHeader('System Maintenance'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Maintenance Mode'),
                  subtitle: const Text('Put system in maintenance mode'),
                  value: maintenanceMode,
                  onChanged: (value) {
                    setState(() => maintenanceMode = value);
                  },
                  activeColor: Colors.orange,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.clear_all, color: Colors.orange),
                  title: const Text('Clear Cache'),
                  subtitle: const Text('Clear all cached data'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _clearCache,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.backup, color: Colors.blue),
                  title: const Text('Backup Database'),
                  subtitle: const Text('Create a database backup'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _backupDatabase,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // System Info
          _buildSectionHeader('System Information'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildInfoRow('Version', '1.0.0'),
                  const Divider(height: 24),
                  _buildInfoRow('Build', '2024.12.02'),
                  const Divider(height: 24),
                  _buildInfoRow('Environment', 'Development'),
                  const Divider(height: 24),
                  _buildInfoRow('Database', 'Connected'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Save Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saveSettings,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Save All Settings',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppTheme.textPrimary,
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 15,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}
