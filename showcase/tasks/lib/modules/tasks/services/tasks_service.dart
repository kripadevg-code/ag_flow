import 'package:ag_flow/ag_flow.dart';
import 'package:ag_showcase_tasks/core/endpoints.dart';
import 'package:ag_showcase_tasks/modules/tasks/models/task.dart';

/// Tasks service.
///
/// The action mixins fix each method's name and types; the bodies below
/// are this Service's own, written against the backend with `get` / `post` / ....
/// [list] sends the declared [pagination]'s query for the page. A resource
/// that supports less mixes in only those actions.
class TasksService extends AgBaseService
    with
        AgListMixin<Task>,
        AgCreateMixin<Task>,
        AgRetrieveMixin<Task, int>,
        AgUpdateMixin<Task, int>,
        AgDestroyMixin<int> {
  TasksService(super.apiProvider);

  static TasksService get instance => AgLocator.find<TasksService>();

  // Pages with ?offset=N&limit=N.
  @override
  AgPagination get pagination => const AgLimitOffsetPagination();

  @override
  Future<List<Task>> list({int page = 1}) => get(
    TaskEndpoints.tasks,
    queryParams: pagination.query(page),
    decode: _tasks,
  );

  /// A feature-specific read, beside the standard actions: one project's
  /// tasks, all at once.
  Future<List<Task>> listForProject(int projectId) => get(
    TaskEndpoints.tasks,
    queryParams: {'projectId': projectId},
    decode: _tasks,
  );

  @override
  Future<Task> create(Task item) => post(
    TaskEndpoints.tasks,
    body: item.toJson(),
    decode: (json) => Task.fromJson(json! as Map<String, dynamic>),
  );

  @override
  Future<Task> retrieve(int id) => get(
    TaskEndpoints.taskById,
    pathParams: {'id': id},
    decode: (json) => Task.fromJson(json! as Map<String, dynamic>),
  );

  @override
  Future<Task> update(int id, Task item) => put(
    TaskEndpoints.taskById,
    pathParams: {'id': id},
    body: item.toJson(),
    decode: (json) => Task.fromJson(json! as Map<String, dynamic>),
  );

  @override
  Future<void> destroy(int id) => delete(TaskEndpoints.taskById, pathParams: {'id': id});

  static List<Task> _tasks(Object? json) => [
    for (final item in json! as List<Object?>) Task.fromJson(item! as Map<String, dynamic>),
  ];
}
