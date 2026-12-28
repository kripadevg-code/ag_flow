import 'package:ag_showcase_store/modules/product/models/product.dart';
import 'package:material_ui/material_ui.dart';

/// The sheet that adds a product, or edits [product] when one is given.
class ProductForm extends StatefulWidget {
  const ProductForm({required this.onSave, this.product, super.key});

  final Product? product;
  final ValueChanged<Product> onSave;

  static Future<void> show(
    BuildContext context, {
    required ValueChanged<Product> onSave,
    Product? product,
  }) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => ProductForm(product: product, onSave: onSave),
  );

  @override
  State<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductForm> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.product?.title);
  late final _price = TextEditingController(text: widget.product?.price.toStringAsFixed(2));
  late final _description = TextEditingController(text: widget.product?.description);

  @override
  void dispose() {
    _title.dispose();
    _price.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.product != null;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              editing ? 'Edit product' : 'Add a product',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (value) => (value ?? '').trim().isEmpty ? 'Enter a name' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _price,
              decoration: const InputDecoration(labelText: 'Price', prefixText: r'$ '),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (value) =>
                  double.tryParse(value ?? '') == null ? 'Enter a price, such as 19.99' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              decoration: const InputDecoration(labelText: 'Description'),
              minLines: 2,
              maxLines: 4,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _save,
              child: Text(editing ? 'Save changes' : 'Add product'),
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final title = _title.text.trim();
    final price = double.parse(_price.text);
    final description = _description.text.trim();
    widget.onSave(
      widget.product?.copyWith(title: title, price: price, description: description) ??
          Product(
            id: 0,
            title: title,
            price: price,
            description: description,
            category: 'electronics',
            image: '',
            ratingRate: 0,
            ratingCount: 0,
          ),
    );
    Navigator.of(context).pop();
  }
}
