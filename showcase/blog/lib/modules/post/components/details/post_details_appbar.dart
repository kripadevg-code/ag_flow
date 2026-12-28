import 'package:material_ui/material_ui.dart';

/// The app bar for the PostDetails page — an edit action (opens a dialog
/// pre-filled with the current title/body) and a delete action.
class PostDetailsAppBar extends AppBar {
  PostDetailsAppBar({
    required VoidCallback onEdit,
    required VoidCallback onDelete,
    super.key,
  }) : super(
         actions: [
           IconButton(
             icon: const Icon(Icons.edit_outlined),
             tooltip: 'Edit story',
             onPressed: onEdit,
           ),
           IconButton(
             icon: const Icon(Icons.delete_outline),
             tooltip: 'Delete story',
             onPressed: onDelete,
           ),
         ],
       );
}
