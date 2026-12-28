import 'package:ag_showcase_store/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// A product's photo, whole, on its white panel.
class ProductPhoto extends StatelessWidget {
  const ProductPhoto({required this.url, this.padding = 18, this.radius = 18, super.key});

  final String url;
  final double padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTheme.photoPanel,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Center(
          child: Image.network(
            url,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.image_not_supported_outlined, color: Colors.black26),
          ),
        ),
      ),
    );
  }
}
