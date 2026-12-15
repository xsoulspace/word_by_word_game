part of '../models.dart';

@freezed
abstract class GameRendererConfig with _$GameRendererConfig {
  const factory GameRendererConfig({@Default(8) int animationSpeed}) =
      _GameRendererConfig;
}
