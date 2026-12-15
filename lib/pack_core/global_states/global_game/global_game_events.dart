part of 'global_game_bloc.dart';

@immutable
@freezed
sealed class GameEvent with _$GameEvent {
  const factory GameEvent.initGlobalGameLevel({
    required LevelModel levelModel,
    @Default(true) bool isNewStart,
    @Default(PlayerStartPointType.fromSpawnPoint)
    PlayerStartPointType playerStartPoint,
    @Default(WindDirection.defaultDirection) WindDirection windDirection,
  }) = InitGlobalGameLevelEvent;
  const factory GameEvent.startPlayingLevel({
    @Default(true) bool shouldRestartTutorial,
  }) = StartPlayingLevelEvent;
  const factory GameEvent.deletePlayerProfile({
    required PlayerProfileModel profile,
  }) = DeletePlayerProfileEvent;
  const factory GameEvent.createPlayerProfile({
    required PlayerProfileModel profile,
  }) = CreatePlayerProfileEvent;
  const factory GameEvent.saveGame() = SaveGameEvent;
  const factory GameEvent.saveCurrentLevel() = SaveCurrentLevelEvent;
  const factory GameEvent.endLevel({
    required bool isPassed,
    required double maxDistance,
  }) = EndLevelEvent;

  static const nonPassedEndLevel = EndLevelEvent(
    isPassed: false,
    maxDistance: 0,
  );
}
