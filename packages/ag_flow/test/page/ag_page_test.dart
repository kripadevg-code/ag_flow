import 'dart:async';

import 'package:ag_flow/ag_flow.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeController extends AgBaseController<String> with AgRetrieve<String> {
  _FakeController() : super(autoLoadOnInit: false);

  Exception? error;

  @override
  Future<String> retrieve() async {
    if (error case final error?) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      throw error;
    }
    return 'data';
  }

  void setState(AgPageState<String> next) => emit(next);
}

Widget _harness(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  group('AgPage — independent state overrides (ag_framework.md §15)', () {
    testWidgets(
      'renders the AG default AgLoading when no loadingBuilder is supplied',
      (
        tester,
      ) async {
        final controller = _FakeController()..setState(const AgPageState.loading());
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _harness(
            AgPage<String>(
              controller: controller,
              builder: (context, data) => Text(data),
            ),
          ),
        );
        expect(find.byType(AgLoading), findsOneWidget);
      },
    );

    testWidgets(
      'renders the AG default AgError when no errorBuilder is supplied',
      (tester) async {
        final controller = _FakeController()..setState(const AgPageState.error('boom'));
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _harness(
            AgPage<String>(
              controller: controller,
              builder: (context, data) => Text(data),
            ),
          ),
        );
        expect(find.byType(AgError), findsOneWidget);
      },
    );

    testWidgets(
      'renders the AG default AgEmpty when no emptyBuilder is supplied',
      (tester) async {
        final controller = _FakeController()..setState(const AgPageState.empty());
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _harness(
            AgPage<String>(
              controller: controller,
              builder: (context, data) => Text(data),
            ),
          ),
        );
        expect(find.byType(AgEmpty), findsOneWidget);
      },
    );

    testWidgets(
      'overriding ONLY errorBuilder leaves Loading and Empty on AG defaults — the core '
      'independent-override guarantee',
      (tester) async {
        final controller = _FakeController();
        addTearDown(controller.dispose);
        Widget build() => _harness(
          AgPage<String>(
            controller: controller,
            builder: (context, data) => Text(data),
            errorBuilder: (context, error, stackTrace, retry) => const Text('custom error'),
          ),
        );

        controller.setState(const AgPageState.loading());
        await tester.pumpWidget(build());
        expect(
          find.byType(AgLoading),
          findsOneWidget,
          reason: 'loadingBuilder was not overridden',
        );

        controller.setState(const AgPageState.empty());
        await tester.pumpWidget(build());
        expect(
          find.byType(AgEmpty),
          findsOneWidget,
          reason: 'emptyBuilder was not overridden',
        );

        controller.setState(const AgPageState.error('boom'));
        await tester.pumpWidget(build());
        expect(find.text('custom error'), findsOneWidget);
        expect(find.byType(AgError), findsNothing);
      },
    );

    testWidgets(
      'a second page overriding ONLY loadingBuilder demonstrates a different override '
      'combination — Error and Empty stay AG defaults there instead',
      (tester) async {
        final controller = _FakeController();
        addTearDown(controller.dispose);
        Widget build() => _harness(
          AgPage<String>(
            controller: controller,
            builder: (context, data) => Text(data),
            loadingBuilder: (context) => const Text('custom loading'),
          ),
        );

        controller.setState(const AgPageState.loading());
        await tester.pumpWidget(build());
        expect(find.text('custom loading'), findsOneWidget);

        controller.setState(const AgPageState.error('boom'));
        await tester.pumpWidget(build());
        expect(find.byType(AgError), findsOneWidget);

        controller.setState(const AgPageState.empty());
        await tester.pumpWidget(build());
        expect(find.byType(AgEmpty), findsOneWidget);
      },
    );

    testWidgets(
      'renders success content via builder, with the AG default fallbacks unused',
      (
        tester,
      ) async {
        final controller = _FakeController()..setState(const AgPageState.success('hello'));
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _harness(
            AgPage<String>(
              controller: controller,
              builder: (context, data) => Text(data),
            ),
          ),
        );
        expect(find.text('hello'), findsOneWidget);
        expect(find.byType(AgLoading), findsNothing);
        expect(find.byType(AgError), findsNothing);
        expect(find.byType(AgEmpty), findsNothing);
      },
    );

    testWidgets('tapping retry in the default AgError calls controller.retry', (
      tester,
    ) async {
      final controller = _FakeController()..setState(const AgPageState.error('boom'));
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _harness(
          AgPage<String>(
            controller: controller,
            builder: (context, data) => Text(data),
          ),
        ),
      );

      await tester.tap(find.text('Retry'));
      await tester.pump();

      expect(controller.state, isA<AgPageSuccess<String>>());
    });
  });

  group('refreshing does not disturb the success subtree', () {
    testWidgets('a scrolled list keeps its position when a refresh starts', (
      tester,
    ) async {
      final controller = _FakeController()..setState(const AgPageState.success('data'));
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _harness(
          AgPage<String>(
            controller: controller,
            onRefresh: () async {},
            builder: (context, data) => ListView(
              children: List<Widget>.generate(
                40,
                (i) => SizedBox(height: 100, child: Text('row-$i')),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
      await tester.pumpAndSettle();
      final offsetBefore = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels;
      expect(offsetBefore, greaterThan(0));

      controller.setState(
        const AgPageSuccess<String>('data', isRefreshing: true),
      );
      await tester.pump();

      expect(
        tester.state<ScrollableState>(find.byType(Scrollable).first).position.pixels,
        offsetBefore,
        reason:
            'the success content must keep its element — changing the '
            'tree shape to slot in the refresh bar re-inflates it and '
            'throws the user back to the top of the list',
      );
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    });

    testWidgets('success content is laid out identically while refreshing', (
      tester,
    ) async {
      final controller = _FakeController()..setState(const AgPageState.success('data'));
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _harness(
          AgPage<String>(
            controller: controller,
            builder: (context, data) => const SizedBox.expand(key: ValueKey('content')),
          ),
        ),
      );
      final sizeBefore = tester.getSize(find.byKey(const ValueKey('content')));

      controller.setState(
        const AgPageSuccess<String>('data', isRefreshing: true),
      );
      await tester.pump();

      expect(
        tester.getSize(find.byKey(const ValueKey('content'))),
        sizeBefore,
        reason:
            'StackFit.passthrough must forward the same constraints the '
            'content had as a direct child, so nothing resizes mid-refresh',
      );
    });
  });

  group('a failed refresh', () {
    final error = Exception('No connection');

    testWidgets('keeps the content, says why, and can be retried', (tester) async {
      final controller = _FakeController()..setState(const AgPageState.success('data'));
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _harness(
          AgPage<String>(controller: controller, builder: (context, data) => Text(data)),
        ),
      );

      controller.error = error;
      for (var i = 0; i < 2; i++) {
        unawaited(controller.refresh());
        await tester.pumpAndSettle();
        expect(find.text('data'), findsOneWidget);
        expect(find.byType(AgError), findsNothing);
        expect(find.text('Exception: No connection'), findsOneWidget);
      }

      controller.error = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(controller.state, const AgPageState.success('data'));
      expect(find.text('Exception: No connection'), findsNothing);
    });

    testWidgets('the message goes away by itself', (tester) async {
      final controller = _FakeController()
        ..setState(const AgPageState.success('data'))
        ..error = error;
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _harness(
          AgPage<String>(controller: controller, builder: (context, data) => Text(data)),
        ),
      );
      unawaited(controller.refresh());
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsOneWidget);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('goes to onRefreshError instead when one is given', (tester) async {
      final controller = _FakeController()
        ..setState(const AgPageState.success('data'))
        ..error = error;
      addTearDown(controller.dispose);
      final errors = <Object>[];
      await tester.pumpWidget(
        _harness(
          AgPage<String>(
            controller: controller,
            onRefreshError: (context, error) => errors.add(error),
            builder: (context, data) => Text(data),
          ),
        ),
      );
      unawaited(controller.refresh());
      await tester.pumpAndSettle();
      expect(errors, [error]);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('without a Scaffold keeps the content and does not throw', (tester) async {
      final controller = _FakeController()
        ..setState(const AgPageState.success('data'))
        ..error = error;
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: AgPage<String>(controller: controller, builder: (context, data) => Text(data)),
        ),
      );
      unawaited(controller.refresh());
      await tester.pumpAndSettle();
      expect(find.text('data'), findsOneWidget);
    });
  });
}
