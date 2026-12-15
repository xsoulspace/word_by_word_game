part of '../router.dart';

class NavigatorPage extends MaterialPage<void> {
  NavigatorPage({
    required Widget child,
    required ValueKey super.key,
    RouterPopper popper = const RouterPopper(),
    super.fullscreenDialog,
  }) : super(
         child: RouterPopScope(popper: popper, child: child),
       );
}
