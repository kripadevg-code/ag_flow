import 'package:ag_flow/ag_flow.dart';
import 'package:ag_showcase_tasks/core/theme/app_theme.dart';
import 'package:ag_showcase_tasks/modules/tasks/controllers/task_details_controller.dart';
import 'package:material_ui/material_ui.dart';

class TaskDetailsPage extends AgBasePage<TaskDetailsController> {
  const TaskDetailsPage({super.key});

  @override
  PreferredSizeWidget? appBar(BuildContext context) => AppBar();

  @override
  Widget buildSuccess(BuildContext context) {
    final task = controller.state.dataOrNull!;
    final theme = Theme.of(context);
    final projectId = task.projectId;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            children: [
              Text(
                task.title,
                style: theme.textTheme.headlineMedium?.copyWith(
                  decoration: task.completed ? TextDecoration.lineThrough : null,
                ),
              ),
              if (task.note.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  task.note,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 28),
              Material(
                color: theme.colorScheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(22),
                child: Column(
                  children: [
                    if (projectId != null)
                      _Fact(
                        icon: AppTheme.projectIcon(projectId),
                        color: AppTheme.projectColor(projectId),
                        label: 'Project',
                        value: task.projectTitle ?? '',
                      ),
                    _Fact(
                      icon: Icons.event_rounded,
                      color: task.isLate ? theme.colorScheme.error : theme.colorScheme.primary,
                      label: 'Due',
                      value: task.isLate ? '${task.dueLabel}, late' : task.dueLabel,
                    ),
                    _Fact(
                      icon: Icons.flag_rounded,
                      color: task.isUrgent ? theme.colorScheme.error : theme.colorScheme.outline,
                      label: 'Priority',
                      value: task.isUrgent ? 'Urgent' : 'Normal',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: SizedBox(
            width: double.infinity,
            child: task.completed
                ? FilledButton.tonalIcon(
                    onPressed: controller.toggleCompleted,
                    icon: const Icon(Icons.undo_rounded),
                    label: const Text('Mark as not done'),
                  )
                : FilledButton.icon(
                    onPressed: controller.toggleCompleted,
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Mark as done'),
                  ),
          ),
        ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.color, required this.label, required this.value});

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(label, style: theme.textTheme.bodyMedium),
      trailing: Text(
        value,
        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}
