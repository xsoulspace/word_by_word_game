part of '../router.dart';

@immutable
class RouterPopper {
  const RouterPopper();
  Future<bool> handleWillPop() async => true;
  bool onPopPage(
    Route<dynamic> route,
    // ignore: avoid_annotating_with_dynamic
    dynamic result,
  ) => route.didPop(result);
}

class RouterPopScope extends StatelessWidget {
  const RouterPopScope({
    required this.child,
    this.popper = const RouterPopper(),
    super.key,
  });
  final RouterPopper popper;
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      WillPopScope(onWillPop: popper.handleWillPop, child: child);
}
