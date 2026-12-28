import 'package:ag_showcase_store/core/bindings/initial_binding.dart';
import 'package:ag_showcase_store/core/routes/app_pages.dart';
import 'package:ag_showcase_store/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  InitialBinding().dependencies();
  runApp(const StoreShowcaseApp());
}

class StoreShowcaseApp extends StatelessWidget {
  const StoreShowcaseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Daily Goods',
      routerConfig: AppPages.router,
      theme: AppTheme.of(Brightness.light),
      darkTheme: AppTheme.of(Brightness.dark),
    );
  }
}
