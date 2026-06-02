import 'package:flutter_riverpod/flutter_riverpod.dart';

// Une classe simple pour structurer nos paramètres
class AppSettings {
  final bool messageNotifications;
  final bool noteNotifications;
  final bool showOnlineStatus;

  const AppSettings({
    this.messageNotifications = true,
    this.noteNotifications = true,
    this.showOnlineStatus = true,
  });

  AppSettings copyWith({
    bool? messageNotifications,
    bool? noteNotifications,
    bool? showOnlineStatus,
  }) {
    return AppSettings(
      messageNotifications: messageNotifications ?? this.messageNotifications,
      noteNotifications: noteNotifications ?? this.noteNotifications,
      showOnlineStatus: showOnlineStatus ?? this.showOnlineStatus,
    );
  }
}

// Le StateNotifier qui va modifier l'état
class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier() : super(const AppSettings());

  void toggleMessageNotifications(bool value) {
    state = state.copyWith(messageNotifications: value);
    // TODO: Tu pourras ajouter ici un appel à FirebaseMessaging pour désactiver les notifications
  }

  void toggleNoteNotifications(bool value) {
    state = state.copyWith(noteNotifications: value);
  }

  void toggleOnlineStatus(bool value) {
    state = state.copyWith(showOnlineStatus: value);
    // TODO: Tu pourras lier ça avec ton UserService pour basculer la visibilité sur Firestore
  }
}

// Le provider global accessible partout
final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier();
});