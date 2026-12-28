import 'package:ag_showcase_store/modules/product/components/product/product_photo.dart';
import 'package:ag_showcase_store/modules/product/models/product.dart';
import 'package:material_ui/material_ui.dart';

/// One product in the grid: its photo, price and rating, with a button that
/// puts it in the bag.
class ProductItem extends StatelessWidget {
  const ProductItem({
    required this.item,
    required this.onTap,
    required this.onAddToBag,
    required this.onDelete,
    super.key,
  });

  final Product item;

  /// Opens the product's page.
  final VoidCallback onTap;

  final VoidCallback onAddToBag;

  /// Deletes the product from the catalog.
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Hero(
                    tag: 'product-${item.id}',
                    child: ProductPhoto(url: item.image),
                  ),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: PopupMenuButton<void>(
                    tooltip: 'More for ${item.title}',
                    icon: const Icon(Icons.more_vert, size: 20, color: Colors.black45),
                    itemBuilder: (context) => [
                      PopupMenuItem(onTap: onDelete, child: const Text('Delete product')),
                    ],
                  ),
                ),
                Positioned(
                  right: 6,
                  bottom: 6,
                  child: IconButton.filled(
                    tooltip: 'Add ${item.title} to bag',
                    onPressed: onAddToBag,
                    icon: const Icon(Icons.add),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  '\$${item.price.toStringAsFixed(2)}',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              const Icon(Icons.star_rounded, size: 16, color: Color(0xFFE09F1F)),
              const SizedBox(width: 2),
              Text('${item.ratingRate}', style: theme.textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            item.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(color: muted, height: 1.3),
          ),
        ],
      ),
    );
  }
}
