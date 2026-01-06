import 'package:flutter_riverpod/legacy.dart';
import '../models/app_settings.dart';

final settingsProvider = StateNotifierProvider<SettingsController, AppSettings>(
  (ref) {
    return SettingsController();
  },
);

class SettingsController extends StateNotifier<AppSettings> {
  SettingsController() : super(AppSettings.defaults);

  void setNotificationSoundEnabled(bool v) =>
      state = state.copyWith(notificationSoundEnabled: v);
  void setLockScreenNotifications(bool v) =>
      state = state.copyWith(lockScreenNotifications: v);
  void setInAppSound(bool v) => state = state.copyWith(inAppSound: v);
  void setSoundName(String v) =>
      state = state.copyWith(notificationSoundName: v);
}
