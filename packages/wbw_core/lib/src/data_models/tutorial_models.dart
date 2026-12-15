// ignore_for_file: invalid_annotation_target

// part of 'data_models.dart';
part of 'data_models.dart';

@immutable
@freezed
abstract class TutorialEventModel with _$TutorialEventModel {
  @JsonSerializable(explicitToJson: true)
  const factory TutorialEventModel({
    @JsonKey(fromJson: LocalizedMap.fromJson)
    required LocalizedMap localizedMap,

    /// what will switch this event to the next
    required List<TutorialUiActionEventModel> completeActions,

    /// Effects for the game which applied when this event fired
    @Default([]) List<TutorialGameEffectModel> gamePreEffects,

    /// Effects for the game which applied after this event
    /// [completeActions] resolved.
    @Default([]) List<TutorialGameEffectModel> gamePostEffects,

    /// The ui item for which the event should be attached and
    /// highlight is shown
    TutorialUiItem? anchorUiItem,
  }) = _TutorialEventModel;

  const TutorialEventModel._();

  factory TutorialEventModel.fromJson(Map<String, dynamic> json) =>
      _$TutorialEventModelFromJson(json);

  bool get isCompleted {
    for (final action in completeActions) {
      if (!action.isCompleted) return false;
    }
    return true;
  }
}

@immutable
@freezed
abstract class TutorialGameEffectModel with _$TutorialGameEffectModel {
  @JsonSerializable(explicitToJson: true)
  const factory TutorialGameEffectModel({
    required TutorialGameEffectName name,
  }) = _TutorialGameEffectModel;

  const TutorialGameEffectModel._();

  factory TutorialGameEffectModel.fromJson(Map<String, dynamic> json) =>
      _$TutorialGameEffectModelFromJson(json);
}

enum PrimitiveBool {
  kTrue(true),
  kFalse(false);

  // ignore: avoid_positional_boolean_parameters
  const PrimitiveBool(this.boolValue);
  final bool boolValue;
}

extension BooleanExtension on bool {
  PrimitiveBool toPrimitiveBool() =>
      PrimitiveBool.values.firstWhere((e) => e.boolValue == this);
}

@immutable
@freezed
abstract class TutorialUiActionEventModel with _$TutorialUiActionEventModel {
  @JsonSerializable(explicitToJson: true)
  const factory TutorialUiActionEventModel({
    /// If [uiItem] is set null and the action
    /// is [TutorialCompleteAction.onClick] then
    /// it means that the action is click on anything
    /// on screen
    required TutorialCompleteAction action,
    TutorialUiItem? uiItem,
    @Default(false) bool isCompleted,
    @Default({})
    Map<PrimitiveBool, List<TutorialGameEffectModel>> boolConsquenses,
  }) = _TutorialUiActionEventModel;

  const TutorialUiActionEventModel._();

  factory TutorialUiActionEventModel.fromJson(
    Map<String, dynamic> json,
  ) => _$TutorialUiActionEventModelFromJson(json);
  static const tutorialOkDialog = TutorialUiActionEventModel(
    action: TutorialCompleteAction.onClick,
    uiItem: TutorialUiItem.tutorialOkDialog,
  );
  static const anchoredOkDialog = TutorialUiActionEventModel(
    action: TutorialCompleteAction.onClick,
    uiItem: TutorialUiItem.anchoredOkDialog,
  );
  static const onClickAnywhere = TutorialUiActionEventModel(
    action: TutorialCompleteAction.onClick,
  );
}

@immutable
@freezed
abstract class TutorialEventsCollectionModel
    with _$TutorialEventsCollectionModel {
  @JsonSerializable(explicitToJson: true)
  const factory TutorialEventsCollectionModel({
    required List<TutorialEventModel> events,
    required TutorialCollectionsName name,
    required int currentIndex,
  }) = _TutorialEventsCollectionModel;

  const TutorialEventsCollectionModel._();

  factory TutorialEventsCollectionModel.fromJson(
    Map<String, dynamic> json,
  ) => _$TutorialEventsCollectionModelFromJson(json);

  TutorialCollectionsProgressModel saveProgress({
    required TutorialCollectionsProgressModel progress,
  }) {
    final updatedIndexes = {...progress.indexes}..[name] = currentIndex;

    return progress.copyWith(indexes: updatedIndexes);
  }

  static TutorialEventsCollectionModel? fromData({
    required TutorialCollectionsProgressModel progress,
    required TutorialCollectionsDataModel data,
    required TutorialCollectionsName name,
  }) {
    final currentIndex = progress.indexes[name] ?? 0;
    final events = data.events[name];
    if (events == null) return null;

    return TutorialEventsCollectionModel(
      name: name,
      currentIndex: currentIndex,
      events: events,
    );
  }

  bool get isCompleted => currentIndex > (events.length - 1);

  TutorialEventModel? get currentEvent {
    final index = currentIndex;
    if (events.isEmpty || index > events.length - 1) return null;

    return events[index];
  }
}

/// Actual tutorial progress for [TutorialCollectionsDataModel]
///
/// To get the progress and the events
/// use [TutorialEventsCollectionModel.fromData]
@immutable
@freezed
abstract class TutorialCollectionsProgressModel
    with _$TutorialCollectionsProgressModel {
  @JsonSerializable(explicitToJson: true)
  const factory TutorialCollectionsProgressModel({
    /// Key - [TutorialCollectionsName]
    /// Value - int index from [TutorialEventsCollectionModel.events]
    required Map<TutorialCollectionsName, int> indexes,
  }) = _TutorialCollectionsProgressModel;

  const TutorialCollectionsProgressModel._();

  factory TutorialCollectionsProgressModel.fromJson(
    Map<String, dynamic> json,
  ) => _$TutorialCollectionsProgressModelFromJson(json);
  static const empty = TutorialCollectionsProgressModel(indexes: {});
}

/// Actual tutorial events
@immutable
@freezed
abstract class TutorialCollectionsDataModel
    with _$TutorialCollectionsDataModel {
  const factory TutorialCollectionsDataModel({
    required Map<TutorialCollectionsName, List<TutorialEventModel>>
    events,
  }) = _TutorialCollectionsDataModel;

  const TutorialCollectionsDataModel._();

  factory TutorialCollectionsDataModel.fromJson(
    Map<String, dynamic> json,
  ) => _$TutorialCollectionsDataModelFromJson(json);
}

enum TutorialCollectionsName { levelIntroduction, archive }
