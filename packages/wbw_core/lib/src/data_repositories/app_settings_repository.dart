import 'package:flutter/cupertino.dart';
import 'package:xsoulspace_foundation/xsoulspace_foundation.dart';

import '../data_models/data_models.dart';
import '../data_sources/data_sources.dart';
import 'base_repository.dart';

final class AppSettingsRepository
    extends BaseLocalRepository<AppSettingsLocalDataSource> {
  AppSettingsRepository({
    required LocalDbI localDb,
    required AppSettingsStore settingsStore,
    String settingsPath = 'app_settings_v1.json',
  }) : super(
         local: AppSettingsLocalDataSourceImpl(
           localDb: localDb,
           settingsStore: settingsStore,
           settingsPath: settingsPath,
         ),
       );

  Future<BrightnessMode> getBrightness() => local.getBrightness();
  Future<void> setBrightness(BrightnessMode brightness) =>
      local.setBrightness(brightness);
  Future<Locale?> getLocale() => local.getLocale();
  Future<void> setLocale(Locale? locale) => local.setLocale(locale);

  Future<AppSettingsModel> getSettings() async => AppSettingsModel(
    brightnessMode: await getBrightness(),
    locale: await getLocale(),
  );
  Future<void> setSettings(AppSettingsModel settings) async {
    await setBrightness(settings.brightnessMode);
    await setLocale(settings.locale);
  }
}
