import 'package:ag_showcase_blog/core/bindings/initial_binding.dart';
import 'package:ag_showcase_blog/core/routes/app_pages.dart';
import 'package:ag_showcase_blog/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  InitialBinding().dependencies();
  runApp(const BlogShowcaseApp());
}

class BlogShowcaseApp extends StatelessWidget {
  const BlogShowcaseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Long Reads',
      routerConfig: AppPages.router,
      theme: AppTheme.of(Brightness.light),
      darkTheme: AppTheme.of(Brightness.dark),
    );
  }
}
