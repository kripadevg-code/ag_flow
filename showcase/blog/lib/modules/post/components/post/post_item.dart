import 'package:ag_showcase_blog/modules/post/components/post/post_byline.dart';
import 'package:ag_showcase_blog/modules/post/components/post/post_cover.dart';
import 'package:ag_showcase_blog/modules/post/models/post.dart';
import 'package:material_ui/material_ui.dart';

/// A story in the list: headline on the left, photo on the right.
class PostItem extends StatelessWidget {
  const PostItem({required this.item, required this.onTap, required this.onDelete, super.key});

  final Post item;

  /// Opens the story.
  final VoidCallback onTap;

  /// Deletes the story.
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox.square(dimension: 92, child: PostCover(post: item, radius: 10)),
              ],
            ),
            Row(
              children: [
                Expanded(child: PostByline(post: item)),
                PopupMenuButton<void>(
                  tooltip: 'More for ${item.title}',
                  icon: Icon(Icons.more_horiz, color: theme.colorScheme.onSurfaceVariant),
                  itemBuilder: (context) => [
                    PopupMenuItem(onTap: onDelete, child: const Text('Delete story')),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
