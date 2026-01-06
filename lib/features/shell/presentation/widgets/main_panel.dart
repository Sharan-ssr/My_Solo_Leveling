import 'package:flutter/material.dart';

class MainPanel extends StatelessWidget {
  const MainPanel({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const neon = Color(0xFFB400FF);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2A1550), Color(0xFF1A0D33)],
        ),
        border: Border.all(color: neon.withOpacity(0.38)),
        boxShadow: [
          BoxShadow(
            blurRadius: 22,
            spreadRadius: 2,
            color: neon.withOpacity(0.14),
          ),
        ],
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(22), child: child),
    );
  }
}
