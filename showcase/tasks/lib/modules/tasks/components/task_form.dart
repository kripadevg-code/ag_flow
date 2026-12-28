import 'package:ag_showcase_tasks/modules/tasks/models/task.dart';
import 'package:material_ui/material_ui.dart';

/// The sheet that adds a task.
class TaskForm extends StatefulWidget {
  const TaskForm({required this.onSave, super.key});

  final ValueChanged<Task> onSave;

  static Future<void> show(BuildContext context, {required ValueChanged<Task> onSave}) =>
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (context) => TaskForm(onSave: onSave),
      );

  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  final _title = TextEditingController();
  int _dueIn = 0;
  bool _urgent = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('New task', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          TextField(
            controller: _title,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'What needs doing?'),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              for (final (days, label) in const [(0, 'Today'), (1, 'Tomorrow'), (7, 'Next week')])
                ChoiceChip(
                  label: Text(label),
                  selected: _dueIn == days,
                  onSelected: (_) => setState(() => _dueIn = days),
                ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Urgent'),
            value: _urgent,
            onChanged: (value) => setState(() => _urgent = value),
          ),
          const SizedBox(height: 8),
          FilledButton(onPressed: _save, child: const Text('Add task')),
        ],
      ),
    );
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    final now = DateTime.now();
    widget.onSave(
      Task(
        id: 0,
        userId: 1,
        title: title,
        completed: false,
        due: DateTime(now.year, now.month, now.day + _dueIn),
        isUrgent: _urgent,
      ),
    );
    Navigator.of(context).pop();
  }
}
