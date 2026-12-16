import 'package:flutter/widgets.dart';

// The browser has no native window to manage, so every operation is a no-op.
Future<void> ensureWindowManagerInitialized() async {}

Future<void> showInitialWindow({
  required Size? size,
  required String title,
}) async {}

Future<void> resizeAndCenterWindow(Size size) async {}

Future<void> closeWindow() async {}

Future<void> minimizeWindow() async {}

Future<void> toggleMaximizeWindow() async {}
