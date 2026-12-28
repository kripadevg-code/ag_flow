import 'package:material_ui/material_ui.dart';

/// The masthead, with the button that writes a new story.
class PostAppBar extends AppBar {
  PostAppBar({required VoidCallback onWrite, required TextStyle? titleStyle, super.key})
    : super(
        toolbarHeight: 68,
        titleSpacing: 20,
        title: Text('Long Reads', style: titleStyle),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_square),
            tooltip: 'Write a story',
            onPressed: onWrite,
          ),
          const SizedBox(width: 8),
        ],
      );
}
