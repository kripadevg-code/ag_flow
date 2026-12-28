import 'package:ag_showcase_tasks/core/network/demo_backend.dart';
import 'package:ag_showcase_tasks/modules/projects/services/projects_service.dart';
import 'package:ag_showcase_tasks/modules/tasks/models/task.dart';
import 'package:ag_showcase_tasks/modules/tasks/services/tasks_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late TasksService tasks;
  late ProjectsService projects;

  setUp(() {
    final backend = DemoBackend();
    tasks = TasksService(backend);
    projects = ProjectsService(backend);
  });

  test('pages by due date, without repeating or skipping a task', () async {
    final first = await tasks.list();
    final second = await tasks.list(page: 2);
    final all = [...first, ...second];

    expect(tasks.pagination.isLastPage(first), isFalse);
    expect(tasks.pagination.isLastPage(second), isTrue);
    expect(all.map((task) => task.id).toSet(), hasLength(all.length));
    final due = [for (final task in all) task.daysLeft!];
    expect(due, [...due]..sort());
  });

  test('keeps writes, and moves the project along', () async {
    final before = await projects.retrieve(1);
    final open = (await tasks.listForProject(1)).firstWhere((task) => !task.completed);
    await tasks.update(open.id, open.copyWith(completed: true));
    expect((await projects.retrieve(1)).doneCount, before.doneCount + 1);

    final added = await tasks.create(
      const Task(id: 0, userId: 1, title: 'New', completed: false, projectId: 1),
    );
    expect((await tasks.retrieve(added.id)).title, 'New');
    await tasks.destroy(added.id);
    expect((await projects.retrieve(1)).taskCount, before.taskCount);
  });
}
