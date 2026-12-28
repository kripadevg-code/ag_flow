import 'dart:async';

import 'package:ag_flow/ag_flow.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeController extends AgBaseController<List<int>> with AgList<int> {
  _FakeController(this._load, {super.autoLoadOnInit});

  final Future<List<int>> Function() _load;
  int loadCallCount = 0;

  @override
  Future<List<int>> list() {
    loadCallCount++;
    return _load();
  }
}

void main() {
  group('AgBaseController lifecycle', () {
    test('starts in initial state without autoLoadOnInit', () {
      final controller = _FakeController(
        () async => [1],
        autoLoadOnInit: false,
      );
      expect(controller.state, const AgPageState<List<int>>.initial());
      expect(controller.loadCallCount, 0);
    });

    test('onInit triggers loadInitial automatically by default', () async {
      final controller = _FakeController(() async => [1, 2, 3])..onAgInit();
      await Future<void>.delayed(Duration.zero);
      expect(controller.loadCallCount, 1);
      expect(controller.state, isA<AgPageSuccess<List<int>>>());
    });

    test('loadInitial transitions loading -> success with data', () async {
      final controller = _FakeController(
        () async => [1, 2, 3],
        autoLoadOnInit: false,
      );

      final future = controller.loadInitial();
      expect(controller.state, const AgPageState<List<int>>.loading());

      await future;
      expect(controller.state, const AgPageState<List<int>>.success([1, 2, 3]));
    });

    test(
      'loadInitial transitions loading -> empty when isEmptyData is true',
      () async {
        final controller = _FakeController(
          () async => <int>[],
          autoLoadOnInit: false,
        );
        await controller.loadInitial();
        expect(controller.state, const AgPageState<List<int>>.empty());
      },
    );

    test(
      'loadInitial transitions loading -> error when list() throws anything',
      () async {
        final controller = _FakeController(
          // A bare String is deliberately used here (not an
          // Exception/Error) to prove AG's catch is truly unconstrained,
          // per its documented contract.
          // ignore: only_throw_errors
          () async => throw 'boom',
          autoLoadOnInit: false,
        );
        await controller.loadInitial();
        expect(controller.state, isA<AgPageError<List<int>>>());
        expect((controller.state as AgPageError<List<int>>).error, 'boom');
      },
    );

    test(
      'refresh keeps previous data visible via isRefreshing while reloading',
      () async {
        var callCount = 0;
        final controller = _FakeController(() async {
          callCount++;
          return callCount == 1 ? [1, 2] : [3, 4];
        }, autoLoadOnInit: false);

        await controller.loadInitial();
        expect(controller.state, const AgPageState<List<int>>.success([1, 2]));

        final refreshFuture = controller.refresh();
        // Previous data must still be visible, marked as refreshing.
        expect(controller.state, isA<AgPageSuccess<List<int>>>());
        expect((controller.state as AgPageSuccess<List<int>>).data, [1, 2]);
        expect(
          (controller.state as AgPageSuccess<List<int>>).isRefreshing,
          isTrue,
        );

        await refreshFuture;
        expect(controller.state, const AgPageState<List<int>>.success([3, 4]));
      },
    );

    test('a failed refresh keeps the data; the next load clears its error', () async {
      final error = StateError('refresh failed');
      var fail = false;
      final controller = _FakeController(
        () async => fail ? throw error : [1, 2],
        autoLoadOnInit: false,
      );

      await controller.loadInitial();
      fail = true;
      await controller.refresh();
      expect(controller.state, AgPageState<List<int>>.success(const [1, 2], refreshError: error));

      fail = false;
      final refreshing = controller.refresh();
      expect(
        controller.state,
        const AgPageState<List<int>>.success([1, 2], isRefreshing: true),
      );
      await refreshing;
      expect(controller.state, const AgPageState<List<int>>.success([1, 2]));
    });

    test('a failed loadInitial shows the error, even over loaded data', () async {
      var fail = false;
      final controller = _FakeController(
        () async => fail ? throw StateError('failed') : [1],
        autoLoadOnInit: false,
      );
      await controller.loadInitial();
      fail = true;
      await controller.loadInitial();
      expect(controller.state, isA<AgPageError<List<int>>>());
    });

    test('retry re-runs the initial load', () async {
      final controller = _FakeController(
        () async => [9],
        autoLoadOnInit: false,
      );
      await controller.loadInitial();
      await controller.retry();
      expect(controller.loadCallCount, 2);
    });
  });

  group('overlapping loads', () {
    // Two loads overlapping is ordinary use — tapping retry twice, or
    // pulling to refresh while the first load is still running — and
    // nothing guarantees the responses come back in the order they were
    // sent. Without a request token the *slower* request wins and
    // silently replaces fresh data with stale data.
    test('a slow earlier load never overwrites a faster later one', () async {
      final pending = <Completer<List<int>>>[];
      final controller = _FakeController(() {
        final completer = Completer<List<int>>();
        pending.add(completer);
        return completer.future;
      }, autoLoadOnInit: false);

      unawaited(controller.loadInitial());
      unawaited(controller.refresh());
      expect(pending, hasLength(2));

      pending[1].complete([2]); // the newer request answers first
      await Future<void>.delayed(Duration.zero);
      pending[0].complete([1]); // the older one straggles in behind it
      await Future<void>.delayed(Duration.zero);

      expect(controller.state.dataOrNull, [2]);
      controller.dispose();
    });

    test('a superseded load that fails does not surface an error', () async {
      final pending = <Completer<List<int>>>[];
      final controller = _FakeController(() {
        final completer = Completer<List<int>>();
        pending.add(completer);
        return completer.future;
      }, autoLoadOnInit: false);

      unawaited(controller.loadInitial());
      unawaited(controller.refresh());

      pending[1].complete([7]);
      await Future<void>.delayed(Duration.zero);
      pending[0].completeError(Exception('stale failure'));
      await Future<void>.delayed(Duration.zero);

      expect(
        controller.state,
        isA<AgPageSuccess<List<int>>>(),
        reason: 'an abandoned request failing must not blank out the screen',
      );
      controller.dispose();
    });
  });
}
