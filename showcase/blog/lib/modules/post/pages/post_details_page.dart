import 'package:ag_flow/ag_flow.dart';
import 'package:ag_showcase_blog/core/arguments/arguments.dart';
import 'package:ag_showcase_blog/core/routes/route_management.dart';
import 'package:ag_showcase_blog/core/theme/app_theme.dart';
import 'package:ag_showcase_blog/modules/post/components/details/post_details_appbar.dart';
import 'package:ag_showcase_blog/modules/post/components/details/post_details_empty.dart';
import 'package:ag_showcase_blog/modules/post/components/details/post_details_error.dart';
import 'package:ag_showcase_blog/modules/post/components/details/post_details_loading.dart';
import 'package:ag_showcase_blog/modules/post/components/post/post_byline.dart';
import 'package:ag_showcase_blog/modules/post/components/post/post_cover.dart';
import 'package:ag_showcase_blog/modules/post/components/post/post_form.dart';
import 'package:ag_showcase_blog/modules/post/controllers/post_details_controller.dart';
import 'package:material_ui/material_ui.dart';

class PostDetailsPage extends AgBasePage<PostDetailsController> {
  const PostDetailsPage({super.key});

  @override
  PreferredSizeWidget? appBar(BuildContext context) => PostDetailsAppBar(
    onEdit: () => _edit(context),
    onDelete: _deleteAndGoBack,
  );

  /// dummyjson never actually removes the post — this is a live
  /// demo of the DELETE call itself, not a persistence guarantee — so on
  /// success we simply pop back to the list rather than trying to reflect
  /// the deletion anywhere.
  Future<void> _deleteAndGoBack() async {
    await controller.destroy();
    RouteManagement.back();
  }

  @override
  WidgetBuilder? get loadingBuilder =>
      (context) => const PostDetailsLoading();

  @override
  Widget Function(BuildContext, Object, StackTrace?, VoidCallback)? get errorBuilder =>
      (context, error, stackTrace, retry) => PostDetailsError(error: error, onRetry: retry);

  @override
  WidgetBuilder? get emptyBuilder =>
      (context) => const PostDetailsEmpty();

  @override
  Widget buildSuccess(BuildContext context) {
    final data = controller.state.dataOrNull!;
    final theme = Theme.of(context);
    return ListView(
      padding: EdgeInsets.only(bottom: 32 + MediaQuery.paddingOf(context).bottom),
      children: [
        AspectRatio(
          aspectRatio: 1.3,
          child: SizedBox(
            width: double.infinity,
            child: PostCover(post: data),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PostByline(post: data),
              const SizedBox(height: 10),
              Text(data.title, style: theme.textTheme.headlineLarge),
              const SizedBox(height: 20),
              Text(
                data.body,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontFamily: AppTheme.serif,
                  fontFamilyFallback: AppTheme.serifFallback,
                  fontSize: 18,
                  height: 1.65,
                ),
              ),
              const SizedBox(height: 28),
              OutlinedButton.icon(
                onPressed: () => RouteManagement.goToPostDetailsCommentsPage(
                  PostDetailsCommentsPageArgument(postId: data.id),
                ),
                icon: const Icon(Icons.chat_bubble_outline, size: 18),
                label: const Text('Read the comments'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _edit(BuildContext context) {
    final data = controller.state.dataOrNull;
    if (data == null) return;
    PostForm.show(context, post: data, onSave: controller.update);
  }
}
