import 'package:ag_showcase_blog/modules/post/models/post.dart';
import 'package:material_ui/material_ui.dart';

/// A story's photo. It fades in over a plain block of the same size, so the
/// text never moves while pictures arrive.
class PostCover extends StatelessWidget {
  const PostCover({required this.post, this.radius = 0, super.key});

  final Post post;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'cover-${post.id}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Image.network(
            post.coverUrl,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            frameBuilder: (context, child, frame, loadedAtOnce) => loadedAtOnce
                ? child
                : AnimatedOpacity(
                    opacity: frame == null ? 0 : 1,
                    duration: const Duration(milliseconds: 300),
                    child: child,
                  ),
            errorBuilder: (context, error, stackTrace) => const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}
