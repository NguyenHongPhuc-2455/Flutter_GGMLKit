import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/services/translation_service.dart';
import '../../main.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final TranslationService _translationService = TranslationService();
  bool _notificationsEnabled = true;
  bool _darkMode = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool('notifications') ?? true;
      _darkMode = prefs.getBool('dark_mode') ?? false;
    });
  }

  Future<void> _saveDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);
    setState(() {
      _darkMode = value;
    });

    // Toggle theme immediately without restart
    if (mounted) {
      UniScanApp.of(context)?.toggleTheme(value);
    }
  }

  Future<void> _saveNotifications(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications', value);
    setState(() {
      _notificationsEnabled = value;
    });
  }

  @override
  void dispose() {
    _translationService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1A1A2E) : Colors.white,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1A1A2E) : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? Colors.white : Colors.black,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Settings',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          // Notification
          _buildSettingTile(
            icon: Icons.notifications_outlined,
            title: 'Notification',
            trailing: Switch(
              value: _notificationsEnabled,
              onChanged: _saveNotifications,
              activeTrackColor: const Color(0xFF2196F3),
            ),
            isDark: isDark,
          ),

          // Dark Mode
          _buildSettingTile(
            icon: Icons.dark_mode_outlined,
            title: 'Dark Mode',
            trailing: Switch(
              value: _darkMode,
              onChanged: _saveDarkMode,
              activeTrackColor: const Color(0xFF2196F3),
            ),
            isDark: isDark,
          ),

          // Language Models
          _buildSettingTile(
            icon: Icons.language,
            title: 'Language Models',
            onTap: () => _showLanguageModelsDialog(),
            isDark: isDark,
          ),

          // Rate App
          _buildSettingTile(
            icon: Icons.star_outline,
            title: 'Rate App',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Opening app store...')),
              );
            },
            isDark: isDark,
          ),

          // Share App
          _buildSettingTile(
            icon: Icons.share_outlined,
            title: 'Share App',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Opening share dialog...')),
              );
            },
            isDark: isDark,
          ),

          // Privacy Policy
          _buildSettingTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy Policy',
            onTap: () => _showPrivacyDialog(),
            isDark: isDark,
          ),

          // Terms and Conditions
          _buildSettingTile(
            icon: Icons.description_outlined,
            title: 'Terms and Conditions',
            onTap: () => _showTermsDialog(),
            isDark: isDark,
          ),

          // Cookies Policy
          _buildSettingTile(
            icon: Icons.cookie_outlined,
            title: 'Cookies Policy',
            onTap: () => _showCookiesDialog(),
            isDark: isDark,
          ),

          // Contact
          _buildSettingTile(
            icon: Icons.email_outlined,
            title: 'Contact',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Opening email client...')),
              );
            },
            isDark: isDark,
          ),

          // Feedback
          _buildSettingTile(
            icon: Icons.feedback_outlined,
            title: 'Feedback',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Opening feedback form...')),
              );
            },
            isDark: isDark,
          ),

          // Logout (if needed)
          _buildSettingTile(
            icon: Icons.logout,
            title: 'Logout',
            onTap: () => _showLogoutDialog(),
            isDark: isDark,
            isDestructive: true,
          ),

          const SizedBox(height: 20),

          // Version info
          Center(
            child: Text(
              'Version 1.0.0',
              style: TextStyle(
                color: isDark ? Colors.white54 : Colors.grey,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    Widget? trailing,
    VoidCallback? onTap,
    required bool isDark,
    bool isDestructive = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Row(
            children: [
              Icon(
                icon,
                color: isDestructive
                    ? Colors.red
                    : (isDark ? Colors.white70 : Colors.black87),
                size: 24,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: isDestructive
                        ? Colors.red
                        : (isDark ? Colors.white : Colors.black87),
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              if (trailing != null)
                trailing
              else if (onTap != null)
                Icon(
                  Icons.chevron_right,
                  color: isDark ? Colors.white38 : Colors.grey,
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLanguageModelsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Language Models'),
        content: const Text(
          'Manage translation language models in the Translation page.\n\n'
          'Models are downloaded automatically when needed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const SingleChildScrollView(
          child: Text(
            'UniScan Privacy Policy\n\n'
            '1. Data Collection\n'
            'We do not collect any personal data. All processing happens on your device.\n\n'
            '2. Data Storage\n'
            'All documents and translations are stored locally on your device.\n\n'
            '3. Third-Party Services\n'
            'We use Google ML Kit for OCR and translation, which may download models from Google servers.\n\n'
            '4. Your Rights\n'
            'You have full control over your data. You can delete all data by uninstalling the app.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showTermsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terms and Conditions'),
        content: const SingleChildScrollView(
          child: Text(
            'UniScan Terms of Service\n\n'
            '1. Acceptance of Terms\n'
            'By using UniScan, you agree to these terms.\n\n'
            '2. Use of Service\n'
            'UniScan is provided "as is" for personal use.\n\n'
            '3. Limitations\n'
            'We are not responsible for any data loss or errors in OCR/translation.\n\n'
            '4. Changes\n'
            'We may update these terms at any time.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showCookiesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cookies Policy'),
        content: const Text(
          'UniScan does not use cookies.\n\n'
          'We only store app preferences locally on your device using SharedPreferences.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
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
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Logged out successfully')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
