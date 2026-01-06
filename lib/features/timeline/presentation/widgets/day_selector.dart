import 'package:flutter/material.dart';

class DaySelector extends StatefulWidget {
  const DaySelector({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  final int selectedIndex; // 0..6 (Mon..Sun)
  final ValueChanged<int> onChanged;

  @override
  State<DaySelector> createState() => _DaySelectorState();
}

class _DaySelectorState extends State<DaySelector> {
  static const _labels = ['M', 'T', 'W', 'Th', 'F', 'S', 'Su'];

  // Must match your UI sizes
  static const double _itemWidth = 58;
  static const double _gap = 10;

  final ScrollController _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    // After first layout, auto-scroll to selected day
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToIndex(widget.selectedIndex, animate: false);
    });
  }

  @override
  void didUpdateWidget(covariant DaySelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToIndex(widget.selectedIndex, animate: true);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _scrollToIndex(int index, {required bool animate}) {
    if (!_controller.hasClients) return;

    final viewport = _controller.position.viewportDimension;
    final itemCenter = index * (_itemWidth + _gap) + _itemWidth / 2;
    final target = (itemCenter - viewport / 2).clamp(
      0.0,
      _controller.position.maxScrollExtent,
    );

    if (animate) {
      _controller.animateTo(
        target,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    } else {
      _controller.jumpTo(target);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ListView.separated(
        controller: _controller,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: _labels.length,
        separatorBuilder: (_, __) => const SizedBox(width: _gap),
        itemBuilder: (context, i) {
          final selected = i == widget.selectedIndex;
          return GestureDetector(
            onTap: () => widget.onChanged(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: _itemWidth,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: selected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.white,
                boxShadow: [
                  if (selected)
                    BoxShadow(
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                      color: Colors.black.withOpacity(0.12),
                    ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                _labels[i],
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : Colors.black87,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
