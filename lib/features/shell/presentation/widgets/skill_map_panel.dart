import 'package:flutter/material.dart';
import '../common/system_widgets.dart';

class SkillMapPanel extends StatelessWidget {
  const SkillMapPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      title: 'Skill Map',
      subtitle: 'UI only for now. Polygon logic will be added later.',
      child: SizedBox(
        height: 220,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Center(
            child: Text(
              'SKILLS\n(UI READY)\n(LOGIC PAUSED)',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.78),
                fontWeight: FontWeight.w900,
                letterSpacing: 1.0,
                height: 1.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
