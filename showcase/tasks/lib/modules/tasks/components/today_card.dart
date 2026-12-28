import 'package:ag_showcase_tasks/core/theme/progress_ring.dart';
import 'package:ag_showcase_tasks/modules/tasks/models/task.dart';
import 'package:material_ui/material_ui.dart';

/// How today is going: what is done, and what is left.
class TodayCard extends StatelessWidget {
  const TodayCard({required this.tasks, super.key});

  /// The tasks due today.
  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onPrimary;
    final done = tasks.where((task) => task.completed).length;
    final left = tasks.length - done;
    final (title, line) = switch ((tasks.length, left)) {
      (0, _) => ('Nothing due today', 'A good day to get ahead.'),
      (_, 0) => ('All done for today', 'That was the last one.'),
      (_, 1) => ('One task left today', '$done of ${tasks.length} done'),
      _ => ('$left tasks left today', '$done of ${tasks.length} done'),
    };
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.headlineSmall?.copyWith(color: ink)),
                const SizedBox(height: 6),
                Text(line, style: theme.textTheme.bodyLarge?.copyWith(color: ink)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          ProgressRing(value: tasks.isEmpty ? 0 : done / tasks.length, color: ink),
        ],
      ),
    );
  }
}
