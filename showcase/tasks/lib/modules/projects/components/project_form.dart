import 'package:ag_showcase_tasks/modules/projects/models/project.dart';
import 'package:material_ui/material_ui.dart';

/// The sheet that adds a project.
class ProjectForm extends StatefulWidget {
  const ProjectForm({required this.onSave, super.key});

  final ValueChanged<Project> onSave;

  static Future<void> show(BuildContext context, {required ValueChanged<Project> onSave}) =>
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (context) => ProjectForm(onSave: onSave),
      );

  @override
  State<ProjectForm> createState() => _ProjectFormState();
}

class _ProjectFormState extends State<ProjectForm> {
  final _title = TextEditingController();
  final _description = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('New project', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          TextField(
            controller: _title,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _description,
            decoration: const InputDecoration(labelText: 'What is it about?'),
            minLines: 2,
            maxLines: 4,
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: _save, child: const Text('Add project')),
        ],
      ),
    );
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    widget.onSave(
      Project(id: 0, userId: 1, title: title, description: _description.text.trim()),
    );
    Navigator.of(context).pop();
  }
}
