import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_colors.dart';
import '../../providers/settings_provider.dart'; // Assure-toi que l'import est correct

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Écouter l'état des paramètres
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: AppColors.headerGradient,
          ),
        ),
      ),
      body: ListView(
        children: [
          _SectionHeader('Notifications'),
          
          SwitchListTile(
            title: const Text('Message notifications'),
            subtitle: const Text('Get notified for new messages'),
            value: settings.messageNotifications, // Dynamique !
            onChanged: (value) {
              settingsNotifier.toggleMessageNotifications(value);
            },
            activeThumbColor: AppColors.burgundy,
          ),
          
          SwitchListTile(
            title: const Text('Note notifications'),
            subtitle: const Text('Get notified for new notes'),
            value: settings.noteNotifications, // Dynamique !
            onChanged: (value) {
              settingsNotifier.toggleNoteNotifications(value);
            },
            activeThumbColor: AppColors.burgundy,
          ),

          _SectionHeader('Privacy'),
          
          SwitchListTile(
            title: const Text('Online status'),
            subtitle: const Text('Show when you are online'),
            value: settings.showOnlineStatus, // Dynamique !
            onChanged: (value) {
              settingsNotifier.toggleOnlineStatus(value);
            },
            activeThumbColor: AppColors.burgundy,
          ),

          _SectionHeader('About'),
          const ListTile(
            title: Text('Version'),
            trailing: Text(
              '1.0.0',
              style: TextStyle(color: AppColors.brown),
            ),
          ),
          ListTile(
            title: const Text('Privacy Policy'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // Action pour ouvrir la politique de confidentialité
            },
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
        child: Text(
          title.toUpperCase(),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: AppColors.brown.withOpacity(0.7),
          ),
        ),
      );
}