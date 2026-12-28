import 'package:material_ui/material_ui.dart';

/// The loading state for the {{component_class_prefix}} page.
/// Generated as a starting point — customize freely, or delete this file
/// and its use in the page to fall back to AG's default loading widget.
class {{component_class_prefix}}Loading extends StatelessWidget {
  const {{component_class_prefix}}Loading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}
