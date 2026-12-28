import 'package:ag_showcase_store/core/bag/bag_button.dart';
import 'package:material_ui/material_ui.dart';

/// The app bar for the ProductDetails page: edit, and the bag.
class ProductDetailsAppBar extends AppBar {
  ProductDetailsAppBar({required VoidCallback onEdit, super.key})
    : super(
        actions: [
          IconButton(icon: const Icon(Icons.edit_outlined), tooltip: 'Edit', onPressed: onEdit),
          const BagButton(),
          const SizedBox(width: 4),
        ],
      );
}
