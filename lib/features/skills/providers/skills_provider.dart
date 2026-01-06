import 'package:flutter_riverpod/legacy.dart';
import '../models/skill.dart';

final skillsProvider = StateNotifierProvider<SkillsController, List<Skill>>((
  ref,
) {
  return SkillsController();
});

class SkillsController extends StateNotifier<List<Skill>> {
  SkillsController() : super(const []);

  void addSkill(Skill s) {
    state = [...state, s];
  }

  void deleteSkill(String id) {
    state = state.where((e) => e.id != id).toList();
  }
}
