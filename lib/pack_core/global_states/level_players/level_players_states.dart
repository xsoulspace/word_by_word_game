// ignore_for_file: invalid_annotation_target

part of 'level_players_bloc.dart';

@immutable
@freezed
abstract class LevelPlayersBlocState with _$LevelPlayersBlocState {
  const factory LevelPlayersBlocState({
    @Default([]) List<PlayerProfileModel> players,
    @Default('') PlayerProfileModelId currentPlayerId,
    @Default(PlayerCharacterModel.empty)
    PlayerCharacterModel playerCharacter,

    /// {@macro focusedObjectId}
    @Default(Gid.empty) Gid focusedObjectGid,
  }) = _LevelPlayersBlocState;
  const LevelPlayersBlocState._();
  static const empty = LevelPlayersBlocState();
  // ignore: prefer_constructors_over_static_methods
  static LevelPlayersBlocState fromModel({
    required LevelPlayersModel levelPlayersModel,
    required LevelCharactersModel levelCharactersModel,
  }) => LevelPlayersBlocState(
    currentPlayerId: levelPlayersModel.currentPlayerId,
    players: levelPlayersModel.players,
    playerCharacter: levelCharactersModel.playerCharacter,
    focusedObjectGid: levelCharactersModel.focusedObjectGid,
  );
  bool get isEmpty => currentPlayerId.isEmpty;
  bool get isNotEmpty => currentPlayerId.isNotEmpty;
}

extension LevelPlayersBlocStateExtension on LevelPlayersBlocState {
  Iterable<PlayerProfileModel> get notCurrentPlayers =>
      players.where((player) => player.id != currentPlayerId);
  PlayerProfileModel get currentPlayer =>
      players.firstWhere((player) => player.id == currentPlayerId);
}
