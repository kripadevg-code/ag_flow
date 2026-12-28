import 'dart:async';

import 'package:ag_flow/src/controller/ag_base_controller.dart';
import 'package:ag_flow/src/page/ag_page_state.dart';
import 'package:ag_flow/src/state/ag_builder.dart';
import 'package:ag_flow/src/widgets/ag_empty.dart';
import 'package:ag_flow/src/widgets/ag_error.dart';
import 'package:ag_flow/src/widgets/ag_loading.dart';
import 'package:material_ui/material_ui.dart';

/// Composes a page (or a section of one) from an [AgBaseController]'s
/// [AgPageState].
///
/// Every state except success has an AG default and may be independently
/// overridden — supplying only [errorBuilder], for example, does not
/// require also supplying [loadingBuilder] or [emptyBuilder].
class AgPage<T> extends StatelessWidget {
  const AgPage({
    required this.controller,
    required this.builder,
    super.key,
    this.loadingBuilder,
    this.errorBuilder,
    this.emptyBuilder,
    this.onRefresh,
    this.onRefreshError,
  });

  /// The controller driving this page's state.
  final AgBaseController<T> controller;

  /// Builds the success-state content. The only required slot — AG has no
  /// sensible default for "your actual screen content".
  final Widget Function(BuildContext context, T data) builder;

  /// Overrides the default [AgLoading]. Null = AG default.
  final WidgetBuilder? loadingBuilder;

  /// Overrides the default [AgError]. Null = AG default.
  final Widget Function(
    BuildContext context,
    Object error,
    StackTrace? stackTrace,
    VoidCallback retry,
  )?
  errorBuilder;

  /// Overrides the default [AgEmpty]. Null = AG default.
  final WidgetBuilder? emptyBuilder;

  /// When supplied, wraps success content in a [RefreshIndicator] that
  /// calls this on pull-to-refresh.
  final Future<void> Function()? onRefresh;

  /// Called when a refresh fails while data is on screen; the data stays.
  /// By default a snack bar shows the error, with a button to try again.
  final void Function(BuildContext context, Object error)? onRefreshError;

  void _showRefreshError(BuildContext context, Object error) {
    // Without a Scaffold there is nowhere to show a snack bar.
    if (Scaffold.maybeOf(context) == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(agErrorText(error)),
          // One with a button stays for good otherwise, even after a refresh
          // that worked or on the next page.
          persist: false,
          action: SnackBarAction(
            label: 'Retry',
            onPressed: () {
              // The page may be gone by the time it is pressed.
              if (!controller.isDisposed) unawaited(controller.refresh());
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return AgBuilder(
      listenable: controller,
      builder: (context) {
        final currentState = controller.state;
        return switch (currentState) {
          AgPageInitial<T>() ||
          AgPageLoading<T>() => loadingBuilder?.call(context) ?? const AgLoading(),
          AgPageError<T>(:final error, :final stackTrace) =>
            errorBuilder?.call(context, error, stackTrace, controller.retry) ??
                AgError(
                  error: error,
                  stackTrace: stackTrace,
                  onRetry: controller.retry,
                ),
          AgPageEmpty<T>() => emptyBuilder?.call(context) ?? const AgEmpty(),
          AgPageSuccess<T>(:final data, :final isRefreshing, :final refreshError) => _buildSuccess(
            context,
            data,
            isRefreshing,
            refreshError,
          ),
        };
      },
    );
  }

  Widget _buildSuccess(BuildContext context, T data, bool isRefreshing, Object? refreshError) {
    // The Stack is unconditional, and that is the point. Moving the
    // success content between "direct child" and "child of a Stack" when
    // a refresh starts changes the widget type at that slot, so Flutter
    // re-inflates the whole subtree — a scrolled list would lose its
    // ScrollPosition and jump back to the top every single refresh.
    // Holding the shape fixed keeps the content's element in place.
    //
    // StackFit.passthrough forwards this widget's own constraints to the
    // content unchanged, so it is laid out exactly as it would be as a
    // direct child — no loose/tight flip, and no resize when a refresh
    // begins.
    final content = Stack(
      fit: StackFit.passthrough,
      children: [
        builder(context, data),
        if (isRefreshing)
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(minHeight: 2),
          ),
      ],
    );
    final refresh = onRefresh;
    return _RefreshErrorListener(
      error: refreshError,
      onError: onRefreshError ?? _showRefreshError,
      child: refresh == null ? content : RefreshIndicator(onRefresh: refresh, child: content),
    );
  }
}

/// Calls [onError] once each time [error] appears.
class _RefreshErrorListener extends StatefulWidget {
  const _RefreshErrorListener({required this.error, required this.onError, required this.child});

  final Object? error;
  final void Function(BuildContext context, Object error) onError;
  final Widget child;

  @override
  State<_RefreshErrorListener> createState() => _RefreshErrorListenerState();
}

class _RefreshErrorListenerState extends State<_RefreshErrorListener> {
  @override
  void didUpdateWidget(_RefreshErrorListener oldWidget) {
    super.didUpdateWidget(oldWidget);
    final error = widget.error;
    if (error == null || identical(error, oldWidget.error)) return;
    // A snack bar can't be shown while the page is building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onError(context, error);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
