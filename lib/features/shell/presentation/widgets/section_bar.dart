import 'package:flutter/material.dart';

class SectionBar extends StatelessWidget {
  const SectionBar({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    const neon = Color(0xFFB400FF);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFF0D0718),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: neon.withOpacity(0.34)),
        boxShadow: [
          BoxShadow(
            blurRadius: 18,
            spreadRadius: 1,
            color: neon.withOpacity(0.10),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.flash_on, color: neon.withOpacity(0.92), size: 18),
          const SizedBox(width: 10),
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}
