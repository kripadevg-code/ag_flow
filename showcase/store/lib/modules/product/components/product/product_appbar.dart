import 'package:ag_flow/ag_flow.dart';
import 'package:ag_showcase_store/core/bag/bag_button.dart';
import 'package:material_ui/material_ui.dart';

/// The shop's app bar: its name, the bag, and the category chips. The chips
/// sit here, not in the list, so they stay while a category loads.
class ProductAppBar extends AppBar {
  ProductAppBar({
    required Listenable listenable,
    required String? Function() category,
    required void Function(String? category) onCategorySelected,
    required VoidCallback onAddProduct,
    required TextStyle? titleStyle,
    super.key,
  }) : super(
         toolbarHeight: 68,
         title: Text('Daily Goods', style: titleStyle),
         actions: [
           const BagButton(),
           PopupMenuButton<void>(
             tooltip: 'More',
             itemBuilder: (context) => [
               PopupMenuItem(onTap: onAddProduct, child: const Text('Add a product')),
             ],
           ),
         ],
         bottom: PreferredSize(
           preferredSize: const Size.fromHeight(60),
           child: SizedBox(
             height: 60,
             child: AgBuilder(
               listenable: listenable,
               builder: (context) => ListView(
                 scrollDirection: Axis.horizontal,
                 padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                 children: [
                   for (final (value, label) in _categories)
                     Padding(
                       padding: const EdgeInsets.only(right: 8),
                       child: ChoiceChip(
                         label: Text(label),
                         selected: category() == value,
                         showCheckmark: false,
                         shape: const StadiumBorder(),
                         onSelected: (_) => onCategorySelected(value),
                       ),
                     ),
                 ],
               ),
             ),
           ),
         ),
       );

  static const _categories = [
    (null, 'All'),
    ("women's clothing", 'Women'),
    ("men's clothing", 'Men'),
    ('jewelery', 'Jewellery'),
    ('electronics', 'Electronics'),
  ];
}
