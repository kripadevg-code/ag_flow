import 'package:ag_flow/ag_flow.dart';
import 'package:ag_showcase_blog/modules/post/components/comments/post_details_comments_appbar.dart';
import 'package:ag_showcase_blog/modules/post/components/comments/post_details_comments_empty.dart';
import 'package:ag_showcase_blog/modules/post/components/comments/post_details_comments_error.dart';
import 'package:ag_showcase_blog/modules/post/components/comments/post_details_comments_loading.dart';
import 'package:ag_showcase_blog/modules/post/controllers/post_details_comments_controller.dart';
import 'package:material_ui/material_ui.dart';

class PostDetailsCommentsPage extends AgBasePage<PostDetailsCommentsController> {
  const PostDetailsCommentsPage({super.key});

  @override
  PreferredSizeWidget? appBar(BuildContext context) => PostDetailsCommentsAppBar();

  @override
  WidgetBuilder? get loadingBuilder =>
      (context) => const PostDetailsCommentsLoading();

  @override
  Widget Function(BuildContext, Object, StackTrace?, VoidCallback)? get errorBuilder =>
      (context, error, stackTrace, retry) => PostDetailsCommentsError(error: error, onRetry: retry);

  @override
  WidgetBuilder? get emptyBuilder =>
      (context) => const PostDetailsCommentsEmpty();

  @override
  Widget buildSuccess(BuildContext context) {
    final comments = controller.state.dataOrNull!;
    final theme = Theme.of(context);
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + MediaQuery.paddingOf(context).bottom),
      itemCount: comments.length,
      separatorBuilder: (context, index) => const Divider(),
      itemBuilder: (context, index) {
        final comment = comments[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                child: Text(comment.author[0]),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      comment.author,
                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(comment.body, style: theme.textTheme.bodyLarge),
                    const SizedBox(height: 6),
                    Text(
                      '${comment.likes} likes',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
