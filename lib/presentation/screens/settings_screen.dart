import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tew/core/theme/app_theme.dart';
import 'package:tew/presentation/providers/auth_provider.dart';
import 'package:tew/presentation/providers/theme_provider.dart';
import 'package:tew/presentation/screens/crud/rack_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final userEmail = Supabase.instance.client.auth.currentUser?.email ?? "User";

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Settings",
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
            ),
            const SizedBox(height: 32),
            
            // User Profile Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white10),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppTheme.primary.withOpacity(0.12),
                    child: const Icon(Icons.person_rounded, color: AppTheme.primary, size: 30),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Account",
                          style: TextStyle(color: AppTheme.textBody, fontSize: 12),
                        ),
                        Text(
                          userEmail,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            _buildSection(
              context,
              "General",
              [
                _buildSettingTile(
                  context,
                  Icons.warehouse_rounded,
                  "Manage Warehouse",
                  "Configure racks and storage locations",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const RackScreen()),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 32),

            _buildSection(
              context,
              "Appearance",
              [
                _buildThemeSelector(context, themeProvider),
              ],
            ),
            const SizedBox(height: 32),

            _buildSection(
              context,
              "Account",
              [
                _buildSettingTile(
                  context,
                  Icons.logout_rounded,
                  "Logout",
                  "Sign out of your account",
                  textColor: Colors.redAccent,
                  onTap: () => _showLogoutDialog(context, auth),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeSelector(BuildContext context, ThemeProvider provider) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Select Theme",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: AppThemeMode.values.map((mode) {
              bool isSelected = provider.mode == mode;
              return GestureDetector(
                onTap: () => provider.setTheme(mode),
                child: Column(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppTheme.getBackground(mode),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? AppTheme.getPrimary(mode) : Colors.white10,
                          width: isSelected ? 3 : 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: AppTheme.getPrimary(mode).withOpacity(0.3),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                )
                              ]
                            : null,
                      ),
                      child: isSelected
                          ? Icon(Icons.check_rounded, color: AppTheme.getPrimary(mode), size: 30)
                          : null,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _getThemeName(mode),
                      style: TextStyle(
                        color: isSelected ? Colors.white : AppTheme.textBody,
                        fontSize: 10,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  String _getThemeName(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.classicDark: return "Classic";
      case AppThemeMode.midnightBlue: return "Midnight";
      case AppThemeMode.emeraldForest: return "Emerald";
      case AppThemeMode.royalPurple: return "Royal";
    }
  }

  void _showLogoutDialog(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to sign out?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              auth.logout();
            },
            child: const Text("Logout", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 12, bottom: 12),
          child: Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: AppTheme.textBody,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              fontSize: 12,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingTile(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle, {
    VoidCallback? onTap,
    Color? textColor,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.black26,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: textColor ?? AppTheme.primary, size: 24),
      ),
      title: Text(title, style: TextStyle(color: textColor ?? Colors.white, fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(color: AppTheme.textBody, fontSize: 13)),
      trailing: onTap != null ? const Icon(Icons.arrow_forward_ios_rounded, color: AppTheme.textBody, size: 16) : null,
      onTap: onTap,
    );
  }
}
