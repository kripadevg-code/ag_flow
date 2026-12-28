import 'package:material_ui/material_ui.dart';

/// A ring that fills as work gets done, with the percentage inside.
class ProgressRing extends StatelessWidget {
  const ProgressRing({required this.value, required this.color, this.size = 76, super.key});

  /// From 0 to 1.
  final double value;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (context, shown, child) => SizedBox.square(
        dimension: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CircularProgressIndicator(
              value: shown,
              strokeWidth: 8,
              strokeCap: StrokeCap.round,
              color: color,
              backgroundColor: color.withValues(alpha: 0.22),
            ),
            Center(
              child: Text(
                '${(value * 100).round()}%',
                style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: size / 4.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
