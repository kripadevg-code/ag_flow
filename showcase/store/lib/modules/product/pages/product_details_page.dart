import 'package:ag_flow/ag_flow.dart';
import 'package:ag_showcase_store/core/bag/bag_service.dart';
import 'package:ag_showcase_store/modules/product/components/details/product_details_appbar.dart';
import 'package:ag_showcase_store/modules/product/components/details/product_details_empty.dart';
import 'package:ag_showcase_store/modules/product/components/details/product_details_error.dart';
import 'package:ag_showcase_store/modules/product/components/details/product_details_loading.dart';
import 'package:ag_showcase_store/modules/product/components/product/product_form.dart';
import 'package:ag_showcase_store/modules/product/components/product/product_photo.dart';
import 'package:ag_showcase_store/modules/product/controllers/product_details_controller.dart';
import 'package:material_ui/material_ui.dart';

class ProductDetailsPage extends AgBasePage<ProductDetailsController> {
  const ProductDetailsPage({super.key});

  @override
  PreferredSizeWidget? appBar(BuildContext context) =>
      ProductDetailsAppBar(onEdit: () => _edit(context));

  @override
  WidgetBuilder? get loadingBuilder =>
      (context) => const ProductDetailsLoading();

  @override
  Widget Function(BuildContext, Object, StackTrace?, VoidCallback)? get errorBuilder =>
      (context, error, stackTrace, retry) => ProductDetailsError(error: error, onRetry: retry);

  @override
  WidgetBuilder? get emptyBuilder =>
      (context) => const ProductDetailsEmpty();

  @override
  Widget buildSuccess(BuildContext context) {
    final data = controller.state.dataOrNull!;
    final theme = Theme.of(context);
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              SizedBox(
                height: 340,
                child: Hero(
                  tag: 'product-${data.id}',
                  child: ProductPhoto(url: data.image, padding: 36, radius: 28),
                ),
              ),
              const SizedBox(height: 24),
              Text(data.title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (var star = 1; star <= 5; star++)
                    Icon(
                      star <= data.ratingRate.round()
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      size: 20,
                      color: const Color(0xFFE09F1F),
                    ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      '${data.ratingRate} from ${data.ratingCount} reviews',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                data.description,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
            // Side by side, or stacked when large text leaves no room.
            child: SizedBox(
              width: double.infinity,
              child: OverflowBar(
                alignment: MainAxisAlignment.spaceBetween,
                overflowSpacing: 8,
                children: [
                  Text(
                    '\$${data.price.toStringAsFixed(2)}',
                    style: theme.textTheme.headlineMedium,
                  ),
                  FilledButton.icon(
                    onPressed: () => BagService.instance.add(data),
                    icon: const Icon(Icons.shopping_bag_outlined),
                    label: const Text('Add to bag'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _edit(BuildContext context) {
    final data = controller.state.dataOrNull;
    if (data == null) return;
    ProductForm.show(context, product: data, onSave: controller.update);
  }
}
