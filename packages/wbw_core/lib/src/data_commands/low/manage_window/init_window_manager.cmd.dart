import 'package:xsoulspace_ui_foundation/xsoulspace_ui_foundation.dart';

import '../../../data_resources/app_settings.src.dart';
import 'window_manager_bridge.dart';

class InitWindowManagerCmd {
  InitWindowManagerCmd({required this.appSettingsResource});
  final AppSettingsResource appSettingsResource;
  Future<void> execute() async {
    // Initialize window manager for desktop platforms
    if (DeviceRuntimeType.isNativeDesktop) {
      await ensureWindowManagerInitialized();

      // Load initial settings to get window size
      final initialSettings = appSettingsResource.value;
      final initialSize = initialSettings.windowSizePreset.size;

      await showInitialWindow(size: initialSize, title: 'Word by Word Game');
    }
  }
}
