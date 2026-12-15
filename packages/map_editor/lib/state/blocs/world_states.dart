part of '../state.dart';

@immutable
@freezed
abstract class WorldState with _$WorldState {
  const factory WorldState({
    @Default(WorldDateTimeModel.zero) WorldDateTimeModel dateTime,
    @Default(WorldDateTimeModel.zero) WorldDateTimeModel lastDateTime,
    @Default(0) int dateTimeDelta,
  }) = _WorldState;
  const WorldState._();
}
