class AppSettings {
  const AppSettings({
    required this.notificationSoundEnabled,
    required this.lockScreenNotifications,
    required this.inAppSound,
    required this.notificationSoundName,
  });

  final bool notificationSoundEnabled;
  final bool lockScreenNotifications;
  final bool inAppSound;
  final String notificationSoundName;

  AppSettings copyWith({
    bool? notificationSoundEnabled,
    bool? lockScreenNotifications,
    bool? inAppSound,
    String? notificationSoundName,
  }) {
    return AppSettings(
      notificationSoundEnabled:
          notificationSoundEnabled ?? this.notificationSoundEnabled,
      lockScreenNotifications:
          lockScreenNotifications ?? this.lockScreenNotifications,
      inAppSound: inAppSound ?? this.inAppSound,
      notificationSoundName:
          notificationSoundName ?? this.notificationSoundName,
    );
  }

  static const defaults = AppSettings(
    notificationSoundEnabled: true,
    lockScreenNotifications: true,
    inAppSound: true,
    notificationSoundName: 'System Pulse',
  );
}
