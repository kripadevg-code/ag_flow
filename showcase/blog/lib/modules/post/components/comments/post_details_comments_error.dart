import 'package:material_ui/material_ui.dart';

/// The error state for the PostDetailsComments page.
/// Generated as a starting point — customize freely, or delete this file
/// and its use in the page to fall back to AG's default error widget.
class PostDetailsCommentsError extends StatelessWidget {
  const PostDetailsCommentsError({
    required this.error,
    required this.onRetry,
    super.key,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Couldn't load the comments",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text('Check your connection, then try again.', textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
