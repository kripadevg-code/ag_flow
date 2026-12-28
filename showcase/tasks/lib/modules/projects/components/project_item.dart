import 'package:ag_showcase_tasks/core/theme/app_theme.dart';
import 'package:ag_showcase_tasks/modules/projects/models/project.dart';
import 'package:material_ui/material_ui.dart';

/// One project, in its own colour, with how far along it is.
class ProjectItem extends StatelessWidget {
  const ProjectItem({
    required this.project,
    required this.onTap,
    required this.onDelete,
    super.key,
  });

  final Project project;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = AppTheme.projectColor(project.id);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 6, 18),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(AppTheme.projectIcon(project.id), color: Colors.white),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            project.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            project.progressLabel,
                            style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<void>(
                      tooltip: 'More for ${project.title}',
                      icon: Icon(Icons.more_vert, color: muted),
                      itemBuilder: (context) => [
                        PopupMenuItem(onTap: onDelete, child: const Text('Delete project')),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: LinearProgressIndicator(
                    value: project.progress,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                    color: color,
                    backgroundColor: color.withValues(alpha: 0.18),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
