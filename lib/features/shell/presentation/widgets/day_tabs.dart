import 'package:flutter/material.dart';

class DayTabs extends StatelessWidget {
  const DayTabs({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  static const _labels = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

  @override
  Widget build(BuildContext context) {
    const neon = Color(0xFFB400FF);

    return SizedBox(
      height: 44,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        scrollDirection: Axis.horizontal,
        itemCount: 7,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final selected = i == selectedIndex;

          return GestureDetector(
            onTap: () => onChanged(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 54,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? neon.withOpacity(0.25)
                    : Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected
                      ? neon.withOpacity(0.75)
                      : Colors.white.withOpacity(0.14),
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          blurRadius: 16,
                          spreadRadius: 1,
                          color: neon.withOpacity(0.25),
                        ),
                      ]
                    : const [],
              ),
              child: Text(
                _labels[i],
                style: TextStyle(
                  color: selected
                      ? Colors.white
                      : Colors.white.withOpacity(0.85),
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
