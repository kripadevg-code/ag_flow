import 'package:ag_flow/ag_flow.dart';
import 'package:ag_showcase_tasks/modules/tasks/models/task.dart';
import 'package:ag_showcase_tasks/modules/tasks/repos/tasks_repo.dart';

/// Paginated tasks list controller.
///
/// Loading and refresh come from [AgBaseController], paging from
/// [AgLoadMore]. [update] and [destroy] change the shown list directly, so
/// a tap is instant and the list keeps its scroll position.
class TasksController extends AgBaseController<List<Task>> with AgLoadMore<Task> {
  TasksController(this._repo);

  final TasksRepo _repo;

  static TasksController get find => AgLocator.find<TasksController>();

  @override
  Future<List<Task>> list({int page = 1}) => _repo.list(page: page);

  @override
  bool isLastPage(List<Task> items) => _repo.isLastPage(items);

  /// Creates the task, then reloads: the backend sorts by due date, so only
  /// it knows where the new task goes.
  Future<void> create(Task item) async {
    await _repo.create(item);
    await refresh();
  }

  /// Replaces the task optimistically: the list shows [item] immediately
  /// and rolls back to the previous value if the backend rejects it.
  Future<void> update(int id, Task item) async {
    final previous = _shown.where((t) => t.id == id).firstOrNull;
    if (previous == null) return;
    _replace(id, item);
    try {
      await _repo.update(id, item);
    } on Object {
      _replace(id, previous); // roll back
    }
  }

  /// Deletes the task, then removes it from the displayed list.
  Future<void> destroy(int id) async {
    await _repo.destroy(id);
    _show(_shown.where((t) => t.id != id).toList());
  }

  /// Toggles the completed flag — a feature-specific method expressed
  /// through the (optimistic) [update] action.
  Future<void> toggleCompleted(Task task) =>
      update(task.id, task.copyWith(completed: !task.completed));

  List<Task> get _shown => state.dataOrNull ?? const [];

  void _show(List<Task> items) => emit(AgPageState.success(items));

  void _replace(int id, Task task) => _show([
    for (final t in _shown)
      if (t.id == id) task else t,
  ]);
}
