import 'package:flutter/widgets.dart';
import 'package:window_manager/legacy.dart';

Future<void> ensureWindowManagerInitialized() =>
    windowManager.ensureInitialized();

Future<void> showInitialWindow({
  required Size? size,
  required String title,
}) async {
  final windowOptions = WindowOptions(
    size: size,
    title: title,
    titleBarStyle: TitleBarStyle.normal,
  );
  await windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });
}

Future<void> resizeAndCenterWindow(Size size) async {
  await windowManager.setSize(size, animate: true);
  await windowManager.center();
}

Future<void> closeWindow() => windowManager.close();

Future<void> minimizeWindow() => windowManager.minimize();

Future<void> toggleMaximizeWindow() async {
  if (await windowManager.isMaximized()) {
    await windowManager.unmaximize();
  } else {
    await windowManager.maximize();
  }
}
