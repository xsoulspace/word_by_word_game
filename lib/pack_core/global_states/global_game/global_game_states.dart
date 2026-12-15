// ignore_for_file: invalid_annotation_target

part of 'global_game_bloc.dart';

@immutable
@Freezed(fromJson: false, toJson: false)
abstract class GlobalGameBlocState with _$GlobalGameBlocState {
  const factory GlobalGameBlocState({
    /// ********************************************
    /// *      RESTORABLE FROM MODEL
    /// ********************************************
    @Default('') GameSaveModelId id,
    @Default(CanvasDataModelId.empty) CanvasDataModelId currentLevelId,

    /// Should be loaded independently, should never be updated
    /// Immutable
    @Default({}) Map<CanvasDataModelId, CanvasDataModel> allCanvasData,

    /// Current Level Model is a model with all level configurations
    /// chosen by the user (players, characters, etc).
    /// It should not be update or changed during the playing the level.
    /// It should be set during the level first initialization
    /// (When the player clicks play button).
    LevelModel? currentLevelModel,
    @Default(WorldDateTimeModel.zero) WorldDateTimeModel dateTime,
    @Default(WorldDateTimeModel.zero) WorldDateTimeModel lastDateTime,

    /// The [playersCollection] is the collection of players characters,
    /// which will be available for user to playe and progress through the game.
    @Default([]) List<PlayerProfileModel> playersCollection,
    @Default([]) List<PlayerCharacterModel> playersCharacters,
    @Default({}) Map<CanvasDataModelId, LevelModel> savedLevels,

    /// ********************************************
    /// *      NON-RESTORABLE
    /// ********************************************
    @Default(0) int dateTimeDelta,
  }) = _GlobalGameBlocState;
  const GlobalGameBlocState._();

  factory GlobalGameBlocState.fromModel(GameSaveModel gameModel) =>
      GlobalGameBlocState(
        currentLevelId: gameModel.currentLevelId,
        currentLevelModel: gameModel.currentLevel,
        id: gameModel.id,
        savedLevels: gameModel.savedLevels,
        dateTime: gameModel.currentLevel?.dateTime ?? WorldDateTimeModel.zero,
        lastDateTime:
            gameModel.currentLevel?.lastDateTime ?? WorldDateTimeModel.zero,
        playersCollection: gameModel.playersCollection,
        playersCharacters: gameModel.playersCharacters,
      );
  static Map<CanvasDataModelId, CanvasDataModel> allCanvasDataFromJson(
    Map<String, dynamic> json,
  ) => json.map(
    (key, value) => MapEntry(
      CanvasDataModelId.fromJson(key),
      CanvasDataModel.fromJson(value),
    ),
  );
  static Map<String, dynamic> allCanvasDataToJson(
    Map<CanvasDataModelId, CanvasDataModel> data,
  ) =>
      data.map((key, value) => MapEntry(key.value, value.toJson()));
}
