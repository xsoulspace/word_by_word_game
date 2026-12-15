// ignore_for_file: invalid_annotation_target
part of 'data_models.dart';

extension type const TechnologyModelId(TechnologyType value) {
  // ignore: avoid_annotating_with_dynamic
  factory TechnologyModelId.fromJson(dynamic value) {
    String val = '';
    if (value case {'value': final String value}) {
      val = value;
    } else if (value case final String value) {
      val = value;
    }
    TechnologyType type;
    try {
      type = TechnologyType.values.byName(val);
      // ignore: avoid_catches_without_on_clauses
    } catch (e) {
      type = TechnologyType.unknown;
    }
    return TechnologyModelId(type);
  }
  dynamic toJson() => value.name;
}

@freezed
abstract class TechnologyTreeProgressModel with _$TechnologyTreeProgressModel {
  @JsonSerializable(explicitToJson: true)
  const factory TechnologyTreeProgressModel({
    @JsonKey(
      fromJson: TechnologyTreeProgressModel._technologiesFromJson,
      toJson: TechnologyTreeProgressModel._technologiesToJson,
    )
    @Default({})
    Map<TechnologyModelId, TechnologyProgressModel> technologies,
    @Default(ScoreModel.zero) ScoreModel investedResearchScore,
  }) = _TechnologyTreeProgressModel;
  factory TechnologyTreeProgressModel.fromJson(
    Map<String, dynamic> json,
  ) => _$TechnologyTreeProgressModelFromJson(json);
  const TechnologyTreeProgressModel._();
  static const empty = TechnologyTreeProgressModel();
  static Map<TechnologyModelId, TechnologyProgressModel> _technologiesFromJson(
    Map<String, dynamic> json,
  ) => json.map(
    (key, value) => MapEntry(
      TechnologyModelId.fromJson(jsonDecode(key)),
      TechnologyProgressModel.fromJson(value),
    ),
  );
  static Map<String, dynamic> _technologiesToJson(
    Map<TechnologyModelId, TechnologyProgressModel> json,
  ) => json.map(
    (key, value) =>
        MapEntry(jsonEncode(key.toJson()), value.toJson()),
  );
}

/// Should be short version of [TechnologyModel]
/// and only to store progress.
@freezed
abstract class TechnologyProgressModel with _$TechnologyProgressModel {
  @JsonSerializable(explicitToJson: true)
  const factory TechnologyProgressModel({
    required TechnologyModelId id,
    required TechnologyUnlockConditionModel unlockCondition,
  }) = _TechnologyProgressModel;
  factory TechnologyProgressModel.fromJson(Map<String, dynamic> json) =>
      _$TechnologyProgressModelFromJson(json);
  const TechnologyProgressModel._();
}

/// Should be used as a source of data [title], [type] for
/// technologies.
///
/// To save changes for [unlockCondition] use [TechnologyProgressModel]
@freezed
abstract class TechnologyModel with _$TechnologyModel {
  @JsonSerializable(explicitToJson: true)
  const factory TechnologyModel({
    required TechnologyModelId id,
    @JsonKey(fromJson: LocalizedMap.fromJson) required LocalizedMap title,
    // TODO(antmalofeev): add icon?
    /// use [TechnologyProgressModel] to store/retrieve actual progress
    required TechnologyUnlockConditionModel unlockCondition,
    @Default(0) int index,
  }) = _TechnologyModel;
  factory TechnologyModel.fromJson(Map<String, dynamic> json) =>
      _$TechnologyModelFromJson(json);
  const TechnologyModel._();
  TechnologyType get type => id.value;
}

@freezed
abstract class TechnologyUnlockConditionModel
    with _$TechnologyUnlockConditionModel {
  @JsonSerializable(explicitToJson: true)
  const factory TechnologyUnlockConditionModel({
    /// Principle: if several words for one language in [languageWords] are used
    /// then [TechnologyModel] is unlocked
    /// for that certain language.
    @JsonKey(fromJson: languageWordsMapFromJson, toJson: languageWordsMapToJson)
    required Map<UiLanguage, List<UsefulWordModel>> languageWords,

    /// one idea is to have minimum words to unlock the technology
    @Default(0) int wordsUnlockThreshold,

    /// total amount of research points invested by user
    /// when he decided to research this technology
    @Default(0.0) double investedResearchPoints,
  }) = _TechnologyUnlockConditionModel;
  factory TechnologyUnlockConditionModel.fromJson(
    Map<String, dynamic> json,
  ) => _$TechnologyUnlockConditionModelFromJson(json);
  const TechnologyUnlockConditionModel._();
}

Map<UiLanguage, List<UsefulWordModel>> languageWordsMapFromJson(
  Map<String, dynamic> json,
) => json.map(
  (key, value) => MapEntry(
    uiLanguageFromJson(key),
    (value as List).map((e) => UsefulWordModel.fromJson(e)).toList(),
  ),
);

Map<String, dynamic> languageWordsMapToJson(
  Map<UiLanguage, List<UsefulWordModel>> map,
) => map.map(
  (key, value) =>
      MapEntry(key.code, value.map((e) => e.toJson()).toList()),
);

@freezed
abstract class UsefulWordModel with _$UsefulWordModel {
  @JsonSerializable(explicitToJson: true)
  const factory UsefulWordModel({
    required FullWordString word,
    @Default(false) bool isUsed,
  }) = _UsefulWordModel;
  factory UsefulWordModel.fromJson(Map<String, dynamic> json) =>
      _$UsefulWordModelFromJson(json);
  const UsefulWordModel._();
}

enum TechnologyType {
  // use for all unknown technologies
  unknown,
  // not used
  safeLanding,
  // not used
  emergencyLanding,
  ascending,
  poweringEngine,
  descending,
  buildingTent,
  buildingWindWaterTower;

  static const Set<TechnologyType> _active = {
    ascending,
    descending,
    buildingTent,
    buildingWindWaterTower,
    poweringEngine,
  };
  static bool checkIsActive(TechnologyType type) =>
      _active.contains(type);
}
