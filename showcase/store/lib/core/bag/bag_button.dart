import 'package:ag_flow/ag_flow.dart';
import 'package:ag_showcase_store/core/bag/bag_service.dart';
import 'package:ag_showcase_store/core/bag/bag_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// The app-bar bag with its live count; opens the [BagSheet].
class BagButton extends StatelessWidget {
  const BagButton({super.key});

  @override
  Widget build(BuildContext context) {
    final bag = BagService.instance;
    return AgBuilder(
      listenable: bag,
      builder: (context) => IconButton(
        tooltip: 'Bag, ${bag.count} items',
        onPressed: () => BagSheet.show(context),
        icon: Badge.count(
          count: bag.count,
          isLabelVisible: bag.count > 0,
          backgroundColor: Theme.of(context).colorScheme.primary,
          textColor: Theme.of(context).colorScheme.onPrimary,
          child: const Icon(Icons.shopping_bag_outlined),
        ),
      ),
    );
  }
}
