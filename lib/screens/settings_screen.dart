import 'package:flutter/material.dart';
import '../models/app_settings.dart';
import '../services/storage_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final StorageService _storageService = StorageService();
  AppSettings _settings = AppSettings();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await _storageService.loadSettings();
    setState(() {
      _settings = settings;
      _isLoading = false;
    });
  }

  Future<void> _saveSettings() async {
    await _storageService.saveSettings(_settings);
  }

  Future<void> _clearAllData() async {
    final firstConfirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        final darkPurple = const Color(0xFF3A1B5A);
        final pureWhite = const Color(0xFFFFFFFF);
        final freshGreen = const Color(0xFF6FCF97);

        return AlertDialog(
          backgroundColor: darkPurple,
          title: Text(
            'Delete all games and sessions?',
            style: TextStyle(color: pureWhite),
          ),
          content: Text(
            'This action will permanently delete all your games and session history.',
            style: TextStyle(color: pureWhite),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Cancel', style: TextStyle(color: pureWhite)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(foregroundColor: freshGreen),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (firstConfirm != true) return;

    final secondConfirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        final darkPurple = const Color(0xFF3A1B5A);
        final pureWhite = const Color(0xFFFFFFFF);
        final freshGreen = const Color(0xFF6FCF97);

        return AlertDialog(
          backgroundColor: darkPurple,
          title: Text(
            'Are you absolutely sure?',
            style: TextStyle(color: pureWhite),
          ),
          content: Text(
            'This cannot be undone. All your data will be permanently deleted.',
            style: TextStyle(color: pureWhite),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Cancel', style: TextStyle(color: pureWhite)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(foregroundColor: freshGreen),
              child: const Text('Delete Everything'),
            ),
          ],
        );
      },
    );

    if (secondConfirm == true && mounted) {
      final success = await _storageService.clearAllData();
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('All data cleared successfully'),
            backgroundColor: Color(0xFF6FCF97),
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final deepBlack = const Color(0xFF0A0A0A);
    final pureWhite = const Color(0xFFFFFFFF);
    final goldenYellow = const Color(0xFFF2C94C);
    final darkPurple = const Color(0xFF3A1B5A);
    final mutedGray = const Color(0xFFBDBDBD);
    final freshGreen = const Color(0xFF6FCF97);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: deepBlack,
        appBar: AppBar(
          backgroundColor: deepBlack,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: pureWhite),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text('Settings', style: TextStyle(color: pureWhite)),
        ),
        body: Center(child: CircularProgressIndicator(color: goldenYellow)),
      );
    }

    return Scaffold(
      backgroundColor: deepBlack,
      appBar: AppBar(
        backgroundColor: deepBlack,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: pureWhite),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Settings', style: TextStyle(color: pureWhite)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Display',
            style: TextStyle(
              color: pureWhite,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: deepBlack,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: darkPurple),
            ),
            child: ListTile(
              title: Text('Sort games by', style: TextStyle(color: pureWhite)),
              subtitle: Text(
                AppSettings.getSortLabel(_settings.sortBy),
                style: TextStyle(color: mutedGray),
              ),
              trailing: Icon(
                Icons.arrow_forward_ios,
                color: goldenYellow,
                size: 16,
              ),
              onTap: () async {
                final result = await showDialog<String>(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      backgroundColor: darkPurple,
                      title: Text(
                        'Sort by',
                        style: TextStyle(color: pureWhite),
                      ),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: AppSettings.sortOptions.map((option) {
                          return RadioListTile<String>(
                            title: Text(
                              AppSettings.getSortLabel(option),
                              style: TextStyle(color: pureWhite),
                            ),
                            value: option,
                            groupValue: _settings.sortBy,
                            activeColor: goldenYellow,
                            onChanged: (value) => Navigator.pop(context, value),
                          );
                        }).toList(),
                      ),
                    );
                  },
                );

                if (result != null) {
                  setState(() {
                    _settings = _settings.copyWith(sortBy: result);
                  });
                  await _saveSettings();
                }
              },
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Notifications',
            style: TextStyle(
              color: pureWhite,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: deepBlack,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: darkPurple),
            ),
            child: SwitchListTile(
              title: Text(
                'Battery warnings',
                style: TextStyle(color: pureWhite),
              ),
              subtitle: Text(
                'Show alerts when battery is low',
                style: TextStyle(color: mutedGray),
              ),
              value: _settings.batteryWarningsEnabled,
              activeColor: goldenYellow,
              onChanged: (value) {
                setState(() {
                  _settings = _settings.copyWith(batteryWarningsEnabled: value);
                });
                _saveSettings();
              },
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Data',
            style: TextStyle(
              color: pureWhite,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: deepBlack,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: darkPurple),
            ),
            child: ListTile(
              title: Text(
                'Clear all data',
                style: TextStyle(color: freshGreen),
              ),
              subtitle: Text(
                'Delete all games and sessions',
                style: TextStyle(color: mutedGray),
              ),
              trailing: Icon(Icons.delete_forever, color: freshGreen),
              onTap: _clearAllData,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'About',
            style: TextStyle(
              color: pureWhite,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: deepBlack,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: darkPurple),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Crowsnal',
                  style: TextStyle(
                    color: pureWhite,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text('Version 1.0.0', style: TextStyle(color: goldenYellow)),
                const SizedBox(height: 12),
                Text(
                  'Gaming activity as ritual',
                  style: TextStyle(color: mutedGray, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
