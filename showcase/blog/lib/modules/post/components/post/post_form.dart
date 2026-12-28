import 'package:ag_showcase_blog/modules/post/models/post.dart';
import 'package:material_ui/material_ui.dart';

/// The sheet that writes a new story, or edits [post] when one is given.
class PostForm extends StatefulWidget {
  const PostForm({required this.onSave, this.post, super.key});

  final Post? post;
  final ValueChanged<Post> onSave;

  static Future<void> show(
    BuildContext context, {
    required ValueChanged<Post> onSave,
    Post? post,
  }) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => PostForm(post: post, onSave: onSave),
  );

  @override
  State<PostForm> createState() => _PostFormState();
}

class _PostFormState extends State<PostForm> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.post?.title);
  late final _body = TextEditingController(text: widget.post?.body);

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.post != null;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              editing ? 'Edit story' : 'Write a story',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Headline'),
              validator: (value) => (value ?? '').trim().isEmpty ? 'Enter a headline' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _body,
              decoration: const InputDecoration(labelText: 'Story'),
              minLines: 5,
              maxLines: 10,
              validator: (value) => (value ?? '').trim().isEmpty ? 'Write something first' : null,
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: _save, child: Text(editing ? 'Save changes' : 'Publish')),
          ],
        ),
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final title = _title.text.trim();
    final body = _body.text.trim();
    widget.onSave(
      widget.post?.copyWith(title: title, body: body) ??
          Post(id: 0, userId: 1, title: title, body: body),
    );
    Navigator.of(context).pop();
  }
}
