import 'package:flutter_riverpod/legacy.dart';

class ProgressionState {
  const ProgressionState({required this.xp});

  final int xp;

  int get level {
    // Simple curve: level increases as xp grows
    // Level 1: 0-99, Level 2: 100-249, Level 3: 250-449, etc.
    if (xp < 100) return 1;
    if (xp < 250) return 2;
    if (xp < 450) return 3;
    if (xp < 700) return 4;
    if (xp < 1000) return 5;
    return 6 + ((xp - 1000) ~/ 500);
  }

  int get nextLevelXp {
    final lvl = level;
    if (lvl == 1) return 100;
    if (lvl == 2) return 250;
    if (lvl == 3) return 450;
    if (lvl == 4) return 700;
    if (lvl == 5) return 1000;
    return 1000 + (lvl - 6 + 1) * 500;
  }

  ProgressionState copyWith({int? xp}) => ProgressionState(xp: xp ?? this.xp);
}

class ProgressionController extends StateNotifier<ProgressionState> {
  ProgressionController() : super(const ProgressionState(xp: 0));

  void addXp(int amount) {
    state = state.copyWith(xp: state.xp + amount);
  }

  void spendXp(int amount) {
    final next = state.xp - amount;
    state = state.copyWith(xp: next < 0 ? 0 : next);
  }
}

final progressionProvider =
    StateNotifierProvider<ProgressionController, ProgressionState>(
      (ref) => ProgressionController(),
    );
