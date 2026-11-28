import 'package:flutter/widgets.dart';

/// Signature used by [PopScope.onPopInvoked].
typedef PopInvokedCallback = void Function(bool didPop);

/// Local compatibility build of Flutter's `PopScope` for the SDK pinned by
/// this project (Flutter 3.13.1, which predates the framework widget).
///
/// It keeps the same API as the framework widget so call sites do not need to
/// change when the SDK is upgraded. It registers a scoped will-pop callback on
/// the enclosing [ModalRoute] instead of using the deprecated `WillPopScope`.
class PopScope extends StatefulWidget {
  const PopScope({
    super.key,
    required this.child,
    this.canPop = true,
    this.onPopInvoked,
  });

  final Widget child;

  /// Whether the enclosing route may be popped by the system back gesture.
  final bool canPop;

  /// Called with `didPop == false` when the pop was vetoed, and with
  /// `didPop == true` when the system is about to pop the route.
  final PopInvokedCallback? onPopInvoked;

  @override
  State<PopScope> createState() => _PopScopeState();
}

class _PopScopeState extends State<PopScope> {
  ModalRoute<dynamic>? _route;
  bool _registered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _unregister();
    _route = ModalRoute.of(context);
    _register();
  }

  @override
  void didUpdateWidget(PopScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.canPop != widget.canPop ||
        oldWidget.onPopInvoked != widget.onPopInvoked) {
      _unregister();
      _register();
    }
  }

  @override
  void dispose() {
    _unregister();
    super.dispose();
  }

  void _register() {
    if (_route == null) return;
    _route!.addScopedWillPopCallback(_willPop);
    _registered = true;
  }

  void _unregister() {
    if (!_registered || _route == null) return;
    _route!.removeScopedWillPopCallback(_willPop);
    _registered = false;
  }

  Future<bool> _willPop() async {
    if (!widget.canPop) {
      widget.onPopInvoked?.call(false);
      return false;
    }
    widget.onPopInvoked?.call(true);
    return true;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
