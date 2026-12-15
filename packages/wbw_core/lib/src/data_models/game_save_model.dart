// ignore_for_file: invalid_annotation_target

part of 'data_models.dart';

typedef GameSaveModelId = String;

enum GameVersion { $1, $2, $3, $4, $5 }

const kLatestGameVersion = GameVersion.$5;

@immutable
@freezed
abstract class GameSaveModel with _$GameSaveModel {
  @JsonSerializable(explicitToJson: true)
  const factory GameSaveModel({
    required GameSaveModelId id,

    /// Id of current level
    required CanvasDataModelId currentLevelId,

    /// Saved level configuration to get player an option to restart a level
    LevelModel? currentLevel,
    @Default(kLatestGameVersion) GameVersion version,

    /// Global players statistics and data.
    @Default([]) List<PlayerProfileModel> playersCollection,
    @Default([]) List<PlayerCharacterModel> playersCharacters,
    @Default(TutorialCollectionsProgressModel.empty)
    TutorialCollectionsProgressModel tutorialProgress,
    @JsonKey(
      fromJson: GameSaveModel._savedLevelsFromJson,
      toJson: GameSaveModel._savedLevelsToJson,
    )
    @Default({})
    Map<CanvasDataModelId, LevelModel> savedLevels,
  }) = _GameModel;
  const GameSaveModel._();
  factory GameSaveModel.fromJson(Map<String, dynamic> json) =>
      _$GameSaveModelFromJson(json);
  static Map<CanvasDataModelId, LevelModel> _savedLevelsFromJson(
    Map<String, dynamic> json,
  ) => json.map(
    (key, value) =>
        MapEntry(CanvasDataModelId.fromJson(key), LevelModel.fromJson(value)),
  );
  static Map<String, dynamic> _savedLevelsToJson(
    Map<CanvasDataModelId, LevelModel> data,
  ) =>
      data.map((key, value) => MapEntry(key.value, value.toJson()));
}
