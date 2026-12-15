// ignore_for_file: invalid_annotation_target

part of 'data_models.dart';

typedef PlayerProfileModelId = String;

/// Only user specific properties.
///
/// For game entity model see [PlayerCharacterModel]
@immutable
@freezed
abstract class PlayerProfileModel with _$PlayerProfileModel {
  @JsonSerializable(explicitToJson: true)
  const factory PlayerProfileModel({
    required PlayerProfileModelId id,
    required int colorValue,
    required String name,
    @JsonKey(
      fromJson: PlayerProfileModel._highscoreFromJson,
      toJson: PlayerProfileModel._highscoreToJson,
    )
    @Default({})
    Map<CanvasDataModelId, PlayerLevelHighscoreModel> levelsHighscores,
    @Default(PlayerHighscoreModel.empty) PlayerHighscoreModel highscore,
  }) = _PlayerProfileModel;
  const PlayerProfileModel._();
  factory PlayerProfileModel.fromJson(Map<String, dynamic> json) =>
      _$PlayerProfileModelFromJson(json);
  factory PlayerProfileModel.create({
    required String name,
    required int colorValue,
  }) => PlayerProfileModel(
    colorValue: colorValue,
    id: IdCreator.create(),
    name: name,
  );
  static const emptyPlayerId = '0';
  static const empty = PlayerProfileModel(
    colorValue: 0xFFFF9000,
    id: emptyPlayerId,
    name: '',
  );
  Color get color => Color(colorValue);

  static Map<CanvasDataModelId, PlayerLevelHighscoreModel> _highscoreFromJson(
    Map<String, dynamic> json,
  ) => json.map(
    (key, value) => MapEntry(
      CanvasDataModelId.fromJson(key),
      PlayerLevelHighscoreModel.fromJson(value),
    ),
  );

  static Map<String, dynamic> _highscoreToJson(
    Map<CanvasDataModelId, PlayerLevelHighscoreModel> map,
  ) => map.map((key, value) => MapEntry(key.value, value.toJson()));
}

@immutable
@freezed
abstract class PlayerHighscoreModel with _$PlayerHighscoreModel {
  @JsonSerializable(explicitToJson: true)
  const factory PlayerHighscoreModel({
    @Default(0) int maxWordsCount,
    @Default(0) int maxLettersCount,
    @Default(0) int totalWordsCount,
    @Default(0) int totalLettersCount,
    @Default(ScoreModel.zero) ScoreModel score,
  }) = _PlayerHighscoreModel;
  const PlayerHighscoreModel._();
  factory PlayerHighscoreModel.fromJson(Map<String, dynamic> json) =>
      _$PlayerHighscoreModelFromJson(json);

  static const empty = PlayerHighscoreModel();
  static const levelPreset = PlayerHighscoreModel(
    score: ScoreModel(value: 200),
  );
}

@immutable
@freezed
abstract class PlayerLevelHighscoreModel with _$PlayerLevelHighscoreModel {
  @JsonSerializable(explicitToJson: true)
  const factory PlayerLevelHighscoreModel({
    required CanvasDataModelId levelId,
    @Default(0) double maxDistance,
    @Default(0) double totalDistance,
    @Default(0) double landingsCount,
    @Default(0) double flightTime,
  }) = _PlayerLevelHighscoreModel;
  const PlayerLevelHighscoreModel._();
  factory PlayerLevelHighscoreModel.fromJson(Map<String, dynamic> json) =>
      _$PlayerLevelHighscoreModelFromJson(json);
}
