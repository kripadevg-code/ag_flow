import 'package:ag_showcase_tasks/core/theme/app_theme.dart';
import 'package:ag_showcase_tasks/modules/tasks/models/task.dart';
import 'package:material_ui/material_ui.dart';

/// One task: tick it off, open it, or delete it.
class TaskItem extends StatelessWidget {
  const TaskItem({
    required this.task,
    required this.onTap,
    required this.onToggle,
    required this.onDelete,
    super.key,
  });

  final Task task;
  final VoidCallback onTap;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final projectId = task.projectId;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Material(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 10, 4, 10),
            child: Row(
              children: [
                IconButton(
                  tooltip: task.completed ? 'Mark as not done' : 'Mark as done',
                  onPressed: onToggle,
                  icon: Icon(
                    task.completed ? Icons.check_circle_rounded : Icons.circle_outlined,
                    size: 28,
                    color: task.completed ? theme.colorScheme.primary : theme.colorScheme.outline,
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: task.completed ? muted : null,
                          decoration: task.completed ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          if (projectId != null) ...[
                            Icon(
                              Icons.circle,
                              size: 9,
                              color: AppTheme.projectColor(projectId),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                task.projectTitle ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(color: muted),
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Text(
                            task.isLate ? 'Late: ${task.dueLabel}' : task.dueLabel,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: task.isLate ? theme.colorScheme.error : muted,
                              fontWeight: task.isLate ? FontWeight.w700 : null,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (task.isUrgent && !task.completed)
                  Icon(
                    Icons.flag_rounded,
                    size: 20,
                    color: theme.colorScheme.error,
                    semanticLabel: 'Urgent',
                  ),
                PopupMenuButton<void>(
                  tooltip: 'More for ${task.title}',
                  icon: Icon(Icons.more_vert, size: 20, color: muted),
                  itemBuilder: (context) => [
                    PopupMenuItem(onTap: onDelete, child: const Text('Delete task')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
