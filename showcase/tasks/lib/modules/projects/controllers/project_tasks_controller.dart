import 'package:ag_flow/ag_flow.dart';
import 'package:ag_showcase_tasks/core/arguments/arguments.dart';
import 'package:ag_showcase_tasks/modules/tasks/models/task.dart';
import 'package:ag_showcase_tasks/modules/tasks/repos/tasks_repo.dart';

/// Nested tasks for a project — a detail-shaped module whose data is a
/// list, reading a collection filtered by a parent argument.
class ProjectTasksController extends AgBaseController<List<Task>> with AgList<Task> {
  ProjectTasksController(this._repo)
    : argument = ProjectTasksPageArgument.fromPathParameters(
        AgRouteData.pathParameters,
      );

  final ProjectTasksPageArgument argument;

  static ProjectTasksController get find => AgLocator.find<ProjectTasksController>();

  final TasksRepo _repo;

  @override
  Future<List<Task>> list() => _repo.listForProject(argument.projectId);

  Future<void> toggleCompleted(Task task) async {
    await _repo.update(task.id, task.copyWith(completed: !task.completed));
    await refresh();
  }

  Future<void> destroy(int id) async {
    await _repo.destroy(id);
    await refresh();
  }
}
