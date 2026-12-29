import 'package:flutter/material.dart';

enum VisualizerState {
  idle,
  listening,
  wakeDetected,
  thinking,
  speaking,
  error,
}

class VoiceVisualizer extends StatefulWidget {
  final VisualizerState state;
  final Color primary;
  final Color accent;
  final String label;

  const VoiceVisualizer({
    super.key,
    required this.state,
    required this.primary,
    required this.accent,
    required this.label,
  });

  @override
  State<VoiceVisualizer> createState() => _VoiceVisualizerState();
}

class _VoiceVisualizerState extends State<VoiceVisualizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeColor =
        widget.state == VisualizerState.error ? Colors.redAccent : widget.accent;

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final scale = switch (widget.state) {
          VisualizerState.idle => 0.96 + (_ctrl.value * 0.04),
          VisualizerState.listening => 0.92 + (_ctrl.value * 0.14),
          VisualizerState.wakeDetected => 1.08,
          VisualizerState.thinking => 0.95 + (_ctrl.value * 0.08),
          VisualizerState.speaking => 0.90 + (_ctrl.value * 0.18),
          VisualizerState.error => 1.0,
        };

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.scale(
              scale: scale,
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      widget.primary.withValues(alpha: 0.25),
                      activeColor.withValues(alpha: 0.08),
                      Colors.transparent,
                    ],
                  ),
                  border: Border.all(color: activeColor, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: activeColor.withValues(alpha: 0.35),
                      blurRadius: 26,
                      spreadRadius: 3,
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    widget.state == VisualizerState.error
                        ? Icons.error_outline
                        : Icons.graphic_eq,
                    size: 64,
                    color: activeColor,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              widget.label.toUpperCase(),
              style: TextStyle(
                color: activeColor,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.4,
              ),
            ),
          ],
        );
      },
    );
  }
}
