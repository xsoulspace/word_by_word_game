// ignore_for_file: invalid_annotation_target

part of 'data_models.dart';

@immutable
@freezed
abstract class LevelPlayersModel with _$LevelPlayersModel {
  @JsonSerializable(explicitToJson: true)
  const factory LevelPlayersModel({
    required List<PlayerProfileModel> players,
    required PlayerProfileModelId currentPlayerId,
  }) = _LevelPlayersModel;
  const LevelPlayersModel._();
  factory LevelPlayersModel.fromJson(Map<String, dynamic> json) =>
      _$LevelPlayersModelFromJson(json);
}
