import 'package:ag_showcase_blog/modules/post/models/post.dart';
import 'package:material_ui/material_ui.dart';

/// The small line with a story's topic, reading time and likes.
class PostByline extends StatelessWidget {
  const PostByline({required this.post, super.key});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final topic = post.topic[0].toUpperCase() + post.topic.substring(1);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: topic,
            style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w700),
          ),
          TextSpan(text: '   ${post.minutesToRead} min read   ${post.likes} likes'),
        ],
      ),
      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
    );
  }
}
