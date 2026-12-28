import 'package:ag_flow/ag_flow.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Plain extends AgBaseController<List<int>> with AgList<int> {
  _Plain([this.items = const [1, 2, 3]]) : super(autoLoadOnInit: false);

  final List<int> items;

  @override
  Future<List<int>> list() async => items;
}

class _Paged extends AgBaseController<List<int>> with AgLoadMore<int> {
  _Paged({this.failPage}) : super(autoLoadOnInit: false);

  int? failPage;
  final List<int> requested = [];

  @override
  Future<List<int>> list({int page = 1}) async {
    requested.add(page);
    if (page == failPage) throw Exception('down');
    if (page > 3) return const [];
    return List.generate(20, (i) => (page - 1) * 20 + i);
  }
}

/// Pages of three rows: too short to scroll on any test screen.
class _ShortPages extends AgBaseController<List<int>> with AgLoadMore<int> {
  _ShortPages({this.failPage}) : super(autoLoadOnInit: false);

  int? failPage;
  final List<int> requested = [];

  @override
  Future<List<int>> list({int page = 1}) async {
    requested.add(page);
    if (page == failPage) throw const AgRepoException('x', kind: AgRepoErrorKind.network);
    return page > 100 ? const [] : List.generate(3, (i) => (page - 1) * 3 + i);
  }
}

Widget _host(AgBaseController<List<int>> controller, {Widget? header}) {
  final list = AgListView<int>(
    controller: controller,
    itemBuilder: (context, item, index) => SizedBox(height: 50, child: Text('item $item')),
  );
  return MaterialApp(
    home: Scaffold(
      body: header == null
          ? list
          : Column(
              children: [
                header,
                Expanded(child: list),
              ],
            ),
    ),
  );
}

Future<void> _scrollToEnd(WidgetTester tester) async {
  await tester.drag(find.byType(CustomScrollView), const Offset(0, -5000));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a plain controller is a plain list — no footer', (
    tester,
  ) async {
    final c = _Plain();
    addTearDown(c.dispose);
    await c.loadInitial();

    await tester.pumpWidget(_host(c));

    expect(find.text('item 1'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('scrolling to the end of an AgLoadMore list loads the next '
      'page', (tester) async {
    final c = _Paged();
    addTearDown(c.dispose);
    await c.loadInitial();
    await tester.pumpWidget(_host(c));

    await _scrollToEnd(tester);

    expect(c.requested, [1, 2]);
    expect(c.state.dataOrNull, hasLength(40));
  });

  testWidgets('a nested horizontal scrollable never pages the outer list', (
    tester,
  ) async {
    final c = _Paged();
    addTearDown(c.dispose);
    await c.loadInitial();
    final carousel = SizedBox(
      height: 40,
      child: ListView(
        key: const Key('carousel'),
        scrollDirection: Axis.horizontal,
        children: [
          for (var i = 0; i < 5; i++) SizedBox(width: 300, child: Text('chip $i')),
        ],
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AgListView<int>(
            controller: c,
            itemBuilder: (context, item, index) =>
                index == 0 ? carousel : SizedBox(height: 50, child: Text('$item')),
          ),
        ),
      ),
    );

    await tester.drag(find.byKey(const Key('carousel')), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(c.requested, [1]);
  });

  testWidgets('a failed page shows retry and never retries itself on '
      'scroll', (tester) async {
    final c = _Paged(failPage: 2);
    addTearDown(c.dispose);
    await c.loadInitial();
    await tester.pumpWidget(_host(c));

    await _scrollToEnd(tester);
    expect(find.text('Retry'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(c.requested, [1, 2], reason: 'scrolling must not retry');

    c.failPage = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(c.requested, [1, 2, 2]);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('separators sit between items only', (tester) async {
    final c = _Plain();
    addTearDown(c.dispose);
    await c.loadInitial();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AgListView<int>(
            controller: c,
            itemBuilder: (context, item, index) => Text('item $item'),
            separatorBuilder: (context, index) => const Divider(),
          ),
        ),
      ),
    );

    expect(find.byType(Divider), findsNWidgets(2));
  });

  testWidgets('the header scrolls away with the items', (tester) async {
    final c = _Paged();
    addTearDown(c.dispose);
    await c.loadInitial();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AgListView<int>(
            controller: c,
            header: const SizedBox(height: 80, child: Text('summary')),
            padding: const EdgeInsets.all(10),
            separatorBuilder: (context, index) => const SizedBox(height: 5),
            itemBuilder: (context, item, index) => SizedBox(height: 50, child: Text('item $item')),
          ),
        ),
      ),
    );

    expect(tester.getTopLeft(find.text('summary')), const Offset(10, 10));
    expect(tester.getTopLeft(find.text('item 0')), const Offset(10, 90));

    await _scrollToEnd(tester);

    expect(find.text('summary'), findsNothing);
    expect(c.requested, [1, 2], reason: 'paging still works under a header');
  });

  testWidgets('without padding the last item stays clear of the system bar, '
      'as in ListView', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 90, bottom: 120);
    addTearDown(tester.view.reset);
    double? bottomSeenByRows;
    Future<Rect> lastItem(Widget list) async {
      await tester.pumpWidget(MaterialApp(home: Material(child: list)));
      await _scrollToEnd(tester);
      return tester.getRect(find.text('item 19'));
    }

    Widget row(BuildContext context, int index) {
      bottomSeenByRows = MediaQuery.paddingOf(context).bottom;
      return SizedBox(height: 50, child: Text('item $index'));
    }

    final plain = _Plain(List.generate(20, (i) => i));
    addTearDown(plain.dispose);
    await plain.loadInitial();
    final ours = await lastItem(
      AgListView<int>(controller: plain, itemBuilder: (context, item, index) => row(context, item)),
    );
    expect(bottomSeenByRows, 0);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      MaterialApp(
        home: Material(child: ListView.builder(itemCount: 20, itemBuilder: row)),
      ),
    );
    await tester.drag(find.byType(ListView), const Offset(0, -5000));
    await tester.pumpAndSettle();
    expect(ours, tester.getRect(find.text('item 19')));
  });

  testWidgets('pages too short to scroll load until the screen is full', (tester) async {
    final c = _ShortPages();
    addTearDown(c.dispose);
    await c.loadInitial();
    await tester.pumpWidget(_host(c));
    await tester.pumpAndSettle();

    // 600 / 50 = 12 rows fill the screen; one more page makes it scroll.
    expect(c.requested, [1, 2, 3, 4, 5]);
  });

  testWidgets('a list that a larger window makes short loads more', (tester) async {
    addTearDown(tester.view.reset);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 100);
    final c = _ShortPages();
    addTearDown(c.dispose);
    await c.loadInitial();
    await tester.pumpWidget(_host(c));
    await tester.pumpAndSettle();
    expect(c.requested, [1]);

    tester.view.physicalSize = const Size(400, 400);
    await tester.pumpAndSettle();
    expect(c.requested, [1, 2, 3]);
  });

  testWidgets('a short list does not hammer a failing backend', (tester) async {
    final c = _ShortPages(failPage: 2);
    addTearDown(c.dispose);
    await c.loadInitial();
    await tester.pumpWidget(_host(c));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    expect(c.requested, [1, 2]);
    expect(find.text('No connection. Check your network.'), findsOneWidget);
  });

  testWidgets('a long list builds only the rows near the screen', (tester) async {
    final c = _Plain(List.generate(100000, (i) => i));
    addTearDown(c.dispose);
    await c.loadInitial();
    var built = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AgListView<int>(
            controller: c,
            header: const SizedBox(height: 50),
            itemBuilder: (context, item, index) {
              built++;
              return SizedBox(height: 50, child: Text('item $item'));
            },
          ),
        ),
      ),
    );
    expect(built, lessThan(30));

    built = 0;
    await c.refresh();
    await tester.pump();
    expect(built, lessThan(60), reason: 'a refresh rebuilds only those rows');
  });
}
