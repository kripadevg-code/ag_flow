import 'package:material_ui/material_ui.dart';

/// The loading state for the PostDetailsComments page.
/// Generated as a starting point — customize freely, or delete this file
/// and its use in the page to fall back to AG's default loading widget.
class PostDetailsCommentsLoading extends StatelessWidget {
  const PostDetailsCommentsLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}
