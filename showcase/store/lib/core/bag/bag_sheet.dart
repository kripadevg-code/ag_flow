import 'package:ag_flow/ag_flow.dart';
import 'package:ag_showcase_store/core/bag/bag_service.dart';
import 'package:ag_showcase_store/modules/product/components/product/product_photo.dart';
import 'package:material_ui/material_ui.dart';

/// The bag's contents, with quantities and the total.
class BagSheet extends StatelessWidget {
  const BagSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const BagSheet(),
  );

  @override
  Widget build(BuildContext context) {
    final bag = BagService.instance;
    final text = Theme.of(context).textTheme;
    return AgBuilder(
      listenable: bag,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Your bag', style: text.headlineSmall),
              const SizedBox(height: 12),
              if (bag.count == 0)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Text('Nothing here yet. Add something you like.'),
                )
              else ...[
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [for (final line in bag.lines) _Line(line: line)],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: Text('Total', style: text.titleMedium)),
                    Text('\$${bag.total.toStringAsFixed(2)}', style: text.headlineSmall),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => _placeOrder(context),
                  child: const Text('Place order'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _placeOrder(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    BagService.instance.clear();
    messenger.showSnackBar(
      const SnackBar(content: Text('Order placed. This is a demo, so nothing was charged.')),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.line});

  final BagLine line;

  @override
  Widget build(BuildContext context) {
    final bag = BagService.instance;
    final product = line.product;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox.square(dimension: 68, child: ProductPhoto(url: product.image, padding: 8)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyMedium,
                ),
                Text(
                  '\$${product.price.toStringAsFixed(2)}',
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove one',
            onPressed: () => bag.removeOne(product),
            icon: const Icon(Icons.remove_circle_outline),
          ),
          Text('${line.quantity}', style: text.titleMedium),
          IconButton(
            tooltip: 'Add one',
            onPressed: () => bag.add(product),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );
  }
}
