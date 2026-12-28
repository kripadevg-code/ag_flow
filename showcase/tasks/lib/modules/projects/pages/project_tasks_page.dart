import 'package:ag_flow/ag_flow.dart';
import 'package:ag_showcase_tasks/core/arguments/arguments.dart';
import 'package:ag_showcase_tasks/core/routes/route_management.dart';
import 'package:ag_showcase_tasks/modules/projects/controllers/project_tasks_controller.dart';
import 'package:ag_showcase_tasks/modules/tasks/components/task_item.dart';
import 'package:ag_showcase_tasks/modules/tasks/models/task.dart';
import 'package:material_ui/material_ui.dart';

/// Nested tasks page — the detail-shaped module whose data is a list.
///
/// Demonstrates a detail-shaped [AgBaseController] loading a collection
/// filtered by a parent argument, rather than a standalone paginated list.
class ProjectTasksPage extends AgBasePage<ProjectTasksController> {
  const ProjectTasksPage({super.key});

  @override
  PreferredSizeWidget? appBar(BuildContext context) => AppBar(title: const Text('Project tasks'));

  @override
  WidgetBuilder? get emptyBuilder =>
      (context) => const Center(child: Text('This project has no tasks yet.'));

  @override
  Widget buildSuccess(BuildContext context) => AgListView<Task>(
    controller: controller,
    itemBuilder: (context, task, index) => TaskItem(
      task: task,
      onTap: () => _open(task),
      onToggle: () => controller.toggleCompleted(task),
      onDelete: () => controller.destroy(task.id),
    ),
  );

  Future<void> _open(Task task) async {
    await RouteManagement.goToTaskDetailsPage(TaskDetailsPageArgument(taskId: task.id));
    if (!controller.isDisposed) await controller.refresh();
  }
}
