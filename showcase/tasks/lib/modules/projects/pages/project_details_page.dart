import 'package:ag_flow/ag_flow.dart';
import 'package:ag_showcase_tasks/core/arguments/arguments.dart';
import 'package:ag_showcase_tasks/core/routes/route_management.dart';
import 'package:ag_showcase_tasks/core/theme/app_theme.dart';
import 'package:ag_showcase_tasks/core/theme/progress_ring.dart';
import 'package:ag_showcase_tasks/modules/projects/controllers/project_details_controller.dart';
import 'package:ag_showcase_tasks/modules/projects/models/project.dart';
import 'package:material_ui/material_ui.dart';

class ProjectDetailsPage extends AgBasePage<ProjectDetailsController> {
  const ProjectDetailsPage({super.key});

  @override
  PreferredSizeWidget? appBar(BuildContext context) => AppBar(
    actions: [
      IconButton(
        icon: const Icon(Icons.delete_outline_rounded),
        tooltip: 'Delete project',
        onPressed: controller.destroy,
      ),
      const SizedBox(width: 4),
    ],
  );

  @override
  Widget buildSuccess(BuildContext context) {
    final project = controller.state.dataOrNull!;
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.projectColor(project.id),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(AppTheme.projectIcon(project.id), color: Colors.white, size: 36),
              const SizedBox(height: 40),
              Text(
                project.title,
                style: theme.textTheme.headlineMedium?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                project.description,
                style: theme.textTheme.bodyLarge?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  ProgressRing(value: project.progress, color: Colors.white),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Text(
                      project.progressLabel,
                      style: theme.textTheme.titleMedium?.copyWith(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: () => _openTasks(project), child: const Text('See the tasks')),
      ],
    );
  }

  /// Tasks may be done there, which moves this project's progress.
  Future<void> _openTasks(Project project) async {
    await RouteManagement.goToProjectTasksPage(ProjectTasksPageArgument(projectId: project.id));
    if (!controller.isDisposed) await controller.refresh();
  }
}
