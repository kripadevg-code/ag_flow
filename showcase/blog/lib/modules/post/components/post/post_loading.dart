import 'package:material_ui/material_ui.dart';

/// The loading state for the Post page: the front page, still blank.
class PostLoading extends StatelessWidget {
  const PostLoading({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    Widget line(double width, double height) => Container(
      width: width,
      height: height,
      margin: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      color: color,
    );
    return Semantics(
      label: 'Loading stories',
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        children: [
          AspectRatio(aspectRatio: 1.45, child: ColoredBox(color: color)),
          Align(alignment: Alignment.centerLeft, child: line(140, 12)),
          line(double.infinity, 28),
          Align(alignment: Alignment.centerLeft, child: line(220, 28)),
          line(double.infinity, 14),
          line(double.infinity, 14),
        ],
      ),
    );
  }
}
