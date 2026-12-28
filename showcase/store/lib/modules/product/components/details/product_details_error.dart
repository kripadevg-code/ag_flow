import 'package:material_ui/material_ui.dart';

/// The error state for the ProductDetails page.
/// Generated as a starting point — customize freely, or delete this file
/// and its use in the page to fall back to AG's default error widget.
class ProductDetailsError extends StatelessWidget {
  const ProductDetailsError({
    required this.error,
    required this.onRetry,
    super.key,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_outlined, size: 44, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text("Couldn't open this product", style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            const Text('Check your connection, then try again.', textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
