import 'package:ag_showcase_store/modules/product/components/product/product_grid.dart';
import 'package:material_ui/material_ui.dart';

/// The loading state for the Product page: the grid, still empty.
class ProductLoading extends StatelessWidget {
  const ProductLoading({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    Widget block({double? width, double? height}) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(18)),
    );
    return Semantics(
      label: 'Loading products',
      child: ProductGrid(
        itemCount: 6,
        itemBuilder: (context, index) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: block(width: double.infinity)),
            const SizedBox(height: 12),
            block(width: 72, height: 16),
            const SizedBox(height: 8),
            block(width: 130, height: 12),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
