import 'package:ag_flow/ag_flow.dart';
import 'package:ag_showcase_tasks/core/arguments/arguments.dart';
import 'package:ag_showcase_tasks/core/auth/auth_service.dart';
import 'package:ag_showcase_tasks/core/routes/route_management.dart';
import 'package:ag_showcase_tasks/modules/tasks/components/task_form.dart';
import 'package:ag_showcase_tasks/modules/tasks/components/task_item.dart';
import 'package:ag_showcase_tasks/modules/tasks/components/today_card.dart';
import 'package:ag_showcase_tasks/modules/tasks/controllers/tasks_controller.dart';
import 'package:ag_showcase_tasks/modules/tasks/models/task.dart';
import 'package:material_ui/material_ui.dart';

class TasksPage extends AgBasePage<TasksController> {
  const TasksPage({super.key});

  @override
  PreferredSizeWidget? appBar(BuildContext context) {
    final greeting = switch (DateTime.now().hour) {
      < 12 => 'Good morning',
      < 18 => 'Good afternoon',
      _ => 'Good evening',
    };
    return AppBar(
      toolbarHeight: 72,
      title: Text(
        '$greeting, ${AuthService.instance.firstName}',
        style: Theme.of(context).textTheme.headlineSmall,
      ),
    );
  }

  @override
  Widget? floatingActionButton(BuildContext context) => FloatingActionButton.extended(
    onPressed: () => TaskForm.show(context, onSave: controller.create),
    icon: const Icon(Icons.add),
    label: const Text('New task'),
  );

  @override
  Widget buildSuccess(BuildContext context) {
    final tasks = controller.state.dataOrNull!;
    return AgListView<Task>(
      controller: controller,
      header: TodayCard(tasks: tasks.where((task) => task.daysLeft == 0).toList()),
      // Room for the button, so it never covers the last task.
      padding: const EdgeInsets.only(bottom: 88),
      itemBuilder: (context, task, index) {
        final startsSection = index == 0 || tasks[index - 1].section != task.section;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (startsSection)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
                child: Text(
                  task.section,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            TaskItem(
              task: task,
              onTap: () => _open(task),
              onToggle: () => controller.toggleCompleted(task),
              onDelete: () => controller.destroy(task.id),
            ),
          ],
        );
      },
    );
  }

  /// The task may be changed on its own page, so the list reloads after it.
  Future<void> _open(Task task) async {
    await RouteManagement.goToTaskDetailsPage(TaskDetailsPageArgument(taskId: task.id));
    if (!controller.isDisposed) await controller.refresh();
  }
}
