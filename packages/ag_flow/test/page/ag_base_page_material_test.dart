import 'package:ag_flow/ag_flow.dart';
import 'package:ag_flow/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// An app on material_ui, with no compatibility bridge and no Scaffold of its
// own: everything a row needs from Material must come from AgBasePage.

class _Controller extends AgBaseController<List<String>> with AgList<String> {
  int loads = 0;

  @override
  Future<List<String>> list() async {
    loads++;
    return ['first', 'second'];
  }
}

class _Page extends AgBasePage<_Controller> {
  const _Page();

  @override
  Widget buildSuccess(BuildContext context) => AgListView<String>(
    controller: controller,
    physics: const AlwaysScrollableScrollPhysics(),
    itemBuilder: (context, item, index) => InkWell(
      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('tapped $item')),
      ),
      child: SizedBox(height: 50, child: Text(item)),
    ),
  );
}

void main() {
  setUp(resetAgFlow);
  tearDown(resetAgFlow);

  testWidgets("rows find the page's Material and Scaffold", (tester) async {
    AgLocator.put(_Controller());
    await tester.pumpWidget(const MaterialApp(home: _Page()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('first'));
    await tester.pumpAndSettle();

    expect(find.text('tapped first'), findsOneWidget);
  });

  testWidgets('pull to refresh finds its localizations', (tester) async {
    final controller = _Controller();
    AgLocator.put(controller);
    await tester.pumpWidget(const MaterialApp(home: _Page()));
    await tester.pumpAndSettle();

    await tester.fling(find.text('first'), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();

    expect(controller.loads, 2);
  });
}
