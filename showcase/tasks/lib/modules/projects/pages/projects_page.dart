import 'package:ag_flow/ag_flow.dart';
import 'package:ag_showcase_tasks/core/arguments/arguments.dart';
import 'package:ag_showcase_tasks/core/routes/route_management.dart';
import 'package:ag_showcase_tasks/modules/projects/components/project_form.dart';
import 'package:ag_showcase_tasks/modules/projects/components/project_item.dart';
import 'package:ag_showcase_tasks/modules/projects/controllers/projects_controller.dart';
import 'package:ag_showcase_tasks/modules/projects/models/project.dart';
import 'package:material_ui/material_ui.dart';

class ProjectsPage extends AgBasePage<ProjectsController> {
  const ProjectsPage({super.key});

  @override
  PreferredSizeWidget? appBar(BuildContext context) => AppBar(
    toolbarHeight: 72,
    title: Text('Projects', style: Theme.of(context).textTheme.headlineSmall),
  );

  @override
  Widget? floatingActionButton(BuildContext context) => FloatingActionButton.extended(
    onPressed: () => ProjectForm.show(context, onSave: controller.create),
    icon: const Icon(Icons.add),
    label: const Text('New project'),
  );

  @override
  Widget buildSuccess(BuildContext context) {
    return AgListView<Project>(
      controller: controller,
      padding: const EdgeInsets.only(bottom: 88),
      itemBuilder: (context, project, index) => ProjectItem(
        project: project,
        onTap: () => _open(project),
        onDelete: () => controller.destroy(project.id),
      ),
    );
  }

  /// The project may be deleted, or its tasks done, before the user is back.
  Future<void> _open(Project project) async {
    await RouteManagement.goToProjectDetailsPage(
      ProjectDetailsPageArgument(projectId: project.id),
    );
    if (!controller.isDisposed) await controller.refresh();
  }
}
