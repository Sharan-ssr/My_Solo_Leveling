import 'package:flutter/material.dart';

class TaskBubble extends StatelessWidget {
  const TaskBubble({
    super.key,
    required this.title,
    required this.description,
    required this.color,
    required this.onDone,
    required this.onMissed,
    required this.onSnooze,
    this.isLocked = false,
    this.lockLabel,
  });

  final String title;
  final String description;
  final Color color;

  final VoidCallback onDone;
  final VoidCallback onMissed;
  final Future<void> Function() onSnooze;

  /// If true: task already resolved (DONE/MISSED). No undo UI.
  final bool isLocked;

  /// Optional label shown when locked (ex: "DONE" / "MISSED")
  final String? lockLabel;

  @override
  Widget build(BuildContext context) {
    // Bigger / more readable bubble
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _openDetails(context),
        child: Container(
          constraints: const BoxConstraints(minHeight: 68),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: color.withOpacity(0.22),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withOpacity(0.60), width: 1.8),
            boxShadow: [
              BoxShadow(
                blurRadius: 18,
                offset: const Offset(0, 10),
                color: Colors.black.withOpacity(0.16),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.95),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 10,
                      spreadRadius: 1,
                      color: color.withOpacity(0.35),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.2,
                    color: Colors.white,
                    height: 1.12,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              if (isLocked)
                _StatusPill(
                  text: (lockLabel ?? 'LOCKED').toUpperCase(),
                  color: color,
                )
              else
                Icon(
                  Icons.chevron_right,
                  color: Colors.white.withOpacity(0.85),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openDetails(BuildContext context) async {
    // Purple tinted panel (not pure black) with crisp contrast
    const panelBg = Color(0xFF170B2A);

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: panelBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title bar
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.95),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 10,
                            spreadRadius: 2,
                            color: color.withOpacity(0.30),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title.toUpperCase(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    if (isLocked)
                      _StatusPill(
                        text: (lockLabel ?? 'LOCKED').toUpperCase(),
                        color: color,
                      ),
                  ],
                ),

                const SizedBox(height: 12),

                // Description panel: high contrast
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.085),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(0.14)),
                  ),
                  child: Text(
                    description.isEmpty ? '—' : description,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.94),
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                      height: 1.38,
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // If locked: no undo, no action buttons
                if (isLocked) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.16),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: color.withOpacity(0.35)),
                    ),
                    child: Text(
                      'This quest is already resolved.\nNo undo.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.10),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: Colors.white.withOpacity(0.14),
                          ),
                        ),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text(
                        'CLOSE',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  // Actions (big tap targets)
                  Row(
                    children: [
                      Expanded(
                        child: _ActionButton(
                          icon: Icons.check_circle,
                          label: 'DONE',
                          onTap: () {
                            Navigator.of(context).pop();
                            onDone();
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ActionButton(
                          icon: Icons.snooze,
                          label: 'SNOOZE',
                          onTap: () async {
                            Navigator.of(context).pop();
                            await onSnooze();
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ActionButton(
                          icon: Icons.cancel,
                          label: 'MISS',
                          onTap: () {
                            Navigator.of(context).pop();
                            onMissed();
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'No undo. Choose wisely.',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.58),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46, // tap target
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white.withOpacity(0.10),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: Colors.white.withOpacity(0.14)),
          ),
        ),
        onPressed: onTap,
        icon: Icon(icon, color: Colors.white),
        label: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.6,
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.text, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.22),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.55)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 12,
          letterSpacing: 0.8,
          height: 1.0,
        ),
      ),
    );
  }
}
