import 'package:ag_flow/ag_flow.dart';
import 'package:ag_showcase_blog/core/arguments/arguments.dart';
import 'package:ag_showcase_blog/core/routes/route_management.dart';
import 'package:ag_showcase_blog/modules/post/components/post/post_appbar.dart';
import 'package:ag_showcase_blog/modules/post/components/post/post_empty.dart';
import 'package:ag_showcase_blog/modules/post/components/post/post_error.dart';
import 'package:ag_showcase_blog/modules/post/components/post/post_form.dart';
import 'package:ag_showcase_blog/modules/post/components/post/post_item.dart';
import 'package:ag_showcase_blog/modules/post/components/post/post_lead.dart';
import 'package:ag_showcase_blog/modules/post/components/post/post_loading.dart';
import 'package:ag_showcase_blog/modules/post/controllers/posts_controller.dart';
import 'package:ag_showcase_blog/modules/post/models/post.dart';
import 'package:material_ui/material_ui.dart';

class PostsPage extends AgBasePage<PostsController> {
  const PostsPage({super.key});

  @override
  PreferredSizeWidget? appBar(BuildContext context) => PostAppBar(
    onWrite: () => PostForm.show(context, onSave: controller.create),
    titleStyle: Theme.of(context).textTheme.headlineMedium,
  );

  @override
  WidgetBuilder? get loadingBuilder =>
      (context) => const PostLoading();

  @override
  Widget Function(BuildContext, Object, StackTrace?, VoidCallback)? get errorBuilder =>
      (context, error, stackTrace, retry) => PostError(error: error, onRetry: retry);

  @override
  WidgetBuilder? get emptyBuilder =>
      (context) => const PostEmpty();

  @override
  Widget buildSuccess(BuildContext context) {
    return AgListView<Post>(
      controller: controller,
      separatorBuilder: (context, index) => const Divider(indent: 20, endIndent: 20),
      itemBuilder: (context, item, index) => index == 0
          ? PostLead(item: item, onTap: () => _open(item))
          : PostItem(
              item: item,
              onTap: () => _open(item),
              onDelete: () => controller.destroy(item.id),
            ),
    );
  }

  void _open(Post item) =>
      RouteManagement.goToPostDetailsPage(PostDetailsPageArgument(postId: item.id));
}
