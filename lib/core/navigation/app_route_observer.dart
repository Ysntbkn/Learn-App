import 'package:flutter/material.dart';

class AppRouteObserver extends RouteObserver<ModalRoute<dynamic>> {
  VoidCallback? onRouteChanged;

  void _notifyRouteChanged() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      onRouteChanged?.call();
    });
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _notifyRouteChanged();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _notifyRouteChanged();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didRemove(route, previousRoute);
    _notifyRouteChanged();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _notifyRouteChanged();
  }
}

final AppRouteObserver appRouteObserver = AppRouteObserver();
