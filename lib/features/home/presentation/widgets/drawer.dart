// lib/core/widgets/main_drawer.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_manager/features/auth/presentation/pages/auth_page.dart';
import 'package:task_manager/core/widgets/custom_text.dart';
import 'package:task_manager/core/themes/theme_provider.dart';


class MainDrawer extends StatelessWidget {
  const MainDrawer({super.key});

  // Logout function with confirmation
  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Logout"),
        content: const Text("Are you sure you want to log out?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
                Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AuthPage()), // Your login page
        (route) => false, // Removes all routes
      );// Close drawer first
            },
            child: const Text("Logout", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    // Get SharedPreferences instance
    final prefs = await SharedPreferences.getInstance();

    // Clear all saved data (or just specific keys)
    await prefs.clear();
    // Or clear only auth-related keys:
    // await prefs.remove('auth_token');
    // await prefs.remove('user_email');
    // await prefs.remove('is_logged_in');

    // Optional: Show success message
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Logged out successfully"),
          backgroundColor: Colors.green,
        ),
      );
    }

    // Navigate to Login Page and remove all previous routes
    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AuthPage()), // Your login page
        (route) => false, // Removes all routes
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          // Drawer Header
          Container(
            height: 220,
            width: double.infinity,
            padding: const EdgeInsets.only(top: 40, bottom: 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.black, Colors.black87],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 50, color: Colors.grey[800]),
                ),
                const SizedBox(height: 12),
                CustomText(
                  text: "John Doe",
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                const SizedBox(height: 4),
                CustomText(
                  text: "john@example.com",
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ],
            ),
          ),

          // Menu Items
          ListTile(
            leading: const Icon(Icons.home_outlined, color: Colors.grey),
            title: CustomText(text: "Home", fontSize: 16),
            onTap: () => Navigator.pop(context),
          ),
            ListTile(
  leading: const Icon(Icons.dark_mode_outlined, color: Colors.grey),
  title: CustomText(text: "Dark Mode", fontSize: 16),
  trailing: Consumer<ThemeProvider>(
    builder: (context, themeProvider, child) => Switch(
      value: themeProvider.isDarkMode,
      onChanged: (value) {
        themeProvider.toggleTheme(value);
      },
    ),
  ),
),

          const Spacer(),

          // Logout Button
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: CustomText(
              text: "Logout",
              fontSize: 16,
              color: Colors.red,
            ),
            onTap: () {
             
              _logout(context); // Then show dialog & logout
            },
          ),

          // Version
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: CustomText(
              text: "Version 1.0.0",
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}