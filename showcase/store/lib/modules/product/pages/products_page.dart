import 'package:ag_flow/ag_flow.dart';
import 'package:ag_showcase_store/core/arguments/arguments.dart';
import 'package:ag_showcase_store/core/bag/bag_service.dart';
import 'package:ag_showcase_store/core/routes/route_management.dart';
import 'package:ag_showcase_store/modules/product/components/product/product_appbar.dart';
import 'package:ag_showcase_store/modules/product/components/product/product_empty.dart';
import 'package:ag_showcase_store/modules/product/components/product/product_error.dart';
import 'package:ag_showcase_store/modules/product/components/product/product_form.dart';
import 'package:ag_showcase_store/modules/product/components/product/product_grid.dart';
import 'package:ag_showcase_store/modules/product/components/product/product_item.dart';
import 'package:ag_showcase_store/modules/product/components/product/product_loading.dart';
import 'package:ag_showcase_store/modules/product/controllers/products_controller.dart';
import 'package:material_ui/material_ui.dart';

class ProductsPage extends AgBasePage<ProductsController> {
  const ProductsPage({super.key});

  @override
  PreferredSizeWidget? appBar(BuildContext context) => ProductAppBar(
    listenable: controller,
    category: () => controller.category,
    onCategorySelected: controller.filterByCategory,
    onAddProduct: () => ProductForm.show(context, onSave: controller.create),
    titleStyle: Theme.of(context).textTheme.headlineMedium,
  );

  @override
  WidgetBuilder? get loadingBuilder =>
      (context) => const ProductLoading();

  @override
  Widget Function(BuildContext, Object, StackTrace?, VoidCallback)? get errorBuilder =>
      (context, error, stackTrace, retry) => ProductError(error: error, onRetry: retry);

  @override
  WidgetBuilder? get emptyBuilder =>
      (context) => const ProductEmpty();

  @override
  Widget buildSuccess(BuildContext context) {
    final products = controller.state.dataOrNull!;
    return ProductGrid(
      itemCount: products.length,
      itemBuilder: (context, index) {
        final item = products[index];
        return ProductItem(
          item: item,
          onTap: () => RouteManagement.goToProductDetailsPage(
            ProductDetailsPageArgument(productId: item.id),
          ),
          onAddToBag: () => BagService.instance.add(item),
          onDelete: () => controller.destroy(item.id),
        );
      },
    );
  }
}
