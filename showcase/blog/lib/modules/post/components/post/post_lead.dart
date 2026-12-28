import 'package:ag_showcase_blog/modules/post/components/post/post_byline.dart';
import 'package:ag_showcase_blog/modules/post/components/post/post_cover.dart';
import 'package:ag_showcase_blog/modules/post/models/post.dart';
import 'package:material_ui/material_ui.dart';

/// The first story, given the front page: a full-width photo and a large
/// headline.
class PostLead extends StatelessWidget {
  const PostLead({required this.item, required this.onTap, super.key});

  final Post item;

  /// Opens the story.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1.45,
            child: SizedBox(
              width: double.infinity,
              child: PostCover(post: item),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PostByline(post: item),
                const SizedBox(height: 8),
                Text(item.title, style: theme.textTheme.headlineLarge),
                const SizedBox(height: 10),
                Text(
                  item.body,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
