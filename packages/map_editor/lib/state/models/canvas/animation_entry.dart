part of '../models.dart';

@freezed
abstract class AnimationEntryModel with _$AnimationEntryModel {
  const factory AnimationEntryModel({
    @Default(0) double frameIndex,
    @Default(0) int framesLength,
    @Default([]) List<String> framesPaths,
  }) = _AnimationEntryModel;
  const AnimationEntryModel._();
  factory AnimationEntryModel.singleFrame(String path) =>
      AnimationEntryModel(framesLength: 1, framesPaths: [path]);
  String get currentFramePath => framesPaths[frameIndex.toInt()];
}
