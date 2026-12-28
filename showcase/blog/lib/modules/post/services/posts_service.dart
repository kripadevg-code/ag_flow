import 'package:ag_flow/ag_flow.dart';
import 'package:ag_showcase_blog/core/endpoints.dart';
import 'package:ag_showcase_blog/modules/post/models/post.dart';

/// dummyjson pages with `?skip=N&limit=N` and wraps the stories as
/// `{"posts": [...], "total": 251}`. Both differences from any other
/// backend stay in this file: the [pagination] line and the `decode` that
/// opens the wrapper. The layers above see a plain `List<Post>`.
class PostsService extends AgBaseService
    with AgListMixin<Post>, AgCreateMixin<Post>, AgDestroyMixin<int> {
  PostsService(super.apiProvider);

  @override
  AgPagination get pagination => const AgLimitOffsetPagination(offsetParam: 'skip', pageSize: 10);

  @override
  Future<List<Post>> list({int page = 1}) => get(
    PostEndpoints.posts,
    queryParams: pagination.query(page),
    decode: (json) => [
      for (final item in (json! as Map<String, dynamic>)['posts'] as List<Object?>)
        Post.fromJson(item! as Map<String, dynamic>),
    ],
  );

  @override
  Future<Post> create(Post item) => post(
    PostEndpoints.addPost,
    body: item.toJson(),
    decode: (json) => Post.fromJson(json! as Map<String, dynamic>),
  );

  @override
  Future<void> destroy(int id) => delete(PostEndpoints.postById, pathParams: {'id': id});
}
