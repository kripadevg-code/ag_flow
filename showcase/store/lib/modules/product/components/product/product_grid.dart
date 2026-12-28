import 'package:material_ui/material_ui.dart';

/// The grid the products and their loading placeholders share, so nothing
/// moves when the products arrive.
class ProductGrid extends StatelessWidget {
  const ProductGrid({required this.itemCount, required this.itemBuilder, super.key});

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) {
    // Text grows with the user's font size, so the tile grows with it.
    final textHeight = MediaQuery.textScalerOf(context).scale(76);
    return GridView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16, 4, 16, 16 + MediaQuery.paddingOf(context).bottom),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 240,
        mainAxisExtent: 200 + textHeight,
        mainAxisSpacing: 20,
        crossAxisSpacing: 14,
      ),
      itemCount: itemCount,
      itemBuilder: itemBuilder,
    );
  }
}
