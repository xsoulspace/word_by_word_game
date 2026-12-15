part of 'level_players_bloc.dart';

@freezed
class LevelPlayerEvent with _$LevelPlayerEvent {
  const factory LevelPlayerEvent.init({
    required LevelPlayersModel playersModel,
    required LevelCharactersModel charactersModel,
  }) = InitLevelPlayersEvent;
  const factory LevelPlayerEvent.switchToNextPlayer() = SwitchToNextPlayerEvent;

  const factory LevelPlayerEvent.changeCharacterPosition({
    required Vector2 position,
  }) = ChangeCharacterPositionEvent;
  const factory LevelPlayerEvent.refuelStorage({
    required ScoreModel score,
  }) = RefuelStorageEvent;
  const factory LevelPlayerEvent.researchTechnology({
    required ScoreModel score,
  }) = ResearchTechnologyEvent;
  const factory LevelPlayerEvent.updatePlayerHighscore({
    required PlayerProfileModelId playerId,
    required ScoreModel score,
    String? word,
  }) = UpdatePlayerHighscoreEvent;
}
