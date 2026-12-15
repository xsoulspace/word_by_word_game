import 'package:flutter/material.dart';

import '../../data_models/data_models.dart';

abstract interface class AppSettingsLocalDataSource {
  Future<void> setBrightness(BrightnessMode brightness);
  Future<BrightnessMode> getBrightness();
  Future<void> setLocale(Locale? locale);
  Future<Locale?> getLocale();
}
