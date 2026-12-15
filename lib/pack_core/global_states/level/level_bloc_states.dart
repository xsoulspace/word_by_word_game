// ignore_for_file: invalid_annotation_target, avoid_classes_with_only_static_members

part of 'level_bloc.dart';

@immutable
@freezed
abstract class LevelBlocState with _$LevelBlocState {
  const factory LevelBlocState({
    @Default(CanvasDataModelId.empty) CanvasDataModelId id,
    @Default(CurrentWordModel()) CurrentWordModel currentWord,
    @Default({}) Map<FullWordString, PlayerProfileModelId> words,
    @Default('') String latestWord,
    @Default(GamePhaseType.entryWord) GamePhaseType phaseType,
    @Default(EnergyMultiplierType.m1)
    EnergyMultiplierType energyMultiplier,

    /// ********************************************
    /// *      NON PERSISTENT
    /// ********************************************
    @Default(WordWarning.none) WordWarning wordWarning,
    @Default(LevelFeaturesSettingsModel.allDisabled)
    LevelFeaturesSettingsModel featuresSettings,
    @Default(defaultLanguage) UiLanguage wordsLanguage,
  }) = _LevelBlocState;
  // ignore: prefer_constructors_over_static_methods
  static LevelBlocState liveFromModel(LevelModel levelModel) =>
      LevelBlocState(
        phaseType: levelModel.phaseType,
        energyMultiplier: levelModel.actionMultiplier,
        currentWord: levelModel.currentWord,
        latestWord: levelModel.latestWord,
        words: levelModel.words,
        id: levelModel.id,
        wordsLanguage: levelModel.wordsLanguage,
        featuresSettings: levelModel.featuresSettings,
      );
}

enum WordWarning { none, isWritten, isNotCorrect }
