import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';

/// Settings page — theme toggle and app preferences.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          children: [
            SwitchListTile(
              title: const Text('Dark Mode'),
              subtitle: Text(isDark ? 'Dark' : 'Light'),
              secondary: Icon(
                isDark ? Icons.dark_mode : Icons.light_mode,
              ),
              value: isDark,
              onChanged: (_) => themeProvider.setThemeMode(
                isDark ? ThemeMode.light : ThemeMode.dark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
