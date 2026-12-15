part of 'tutorial_bloc.dart';

@Freezed(toJson: false, fromJson: false)
class TutorialEvent with _$TutorialEvent {
  const factory TutorialEvent.complete() = CompleteTutorialEvent;
  const factory TutorialEvent.loadTutorialProgress({
    required TutorialCollectionsProgressModel progress,
  }) = LoadTutorialsProgressEvent;
  const factory TutorialEvent.start({
    required TutorialCollectionsName tutorialName,
    required bool shouldContinueIfPlayed,
    required bool shouldStartFromBeginning,
  }) = StartTutorialEvent;
  const factory TutorialEvent.next({
    @Default(NextTutorialEventType.next) NextTutorialEventType action,
  }) = NextTutorialEvent;
  const factory TutorialEvent.uiAction({
    required TutorialCompleteAction action,
    TutorialUiItem? key,
    @Default('') String stringValue,
    @Default(false) bool boolValue,
  }) = TutorialUiActionEvent;
}

enum NextTutorialEventType { complete, next, previous }
