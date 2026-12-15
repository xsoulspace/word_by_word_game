import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:wbw_core/wbw_core.dart';
import 'package:word_by_word_game/pack_core/global_states/global_states.dart';

part 'weather_cubit.freezed.dart';

@freezed
abstract class WeatherCubitState with _$WeatherCubitState {
  const factory WeatherCubitState({
    /// idea that current weather always first.
    /// With weather completed, [weathers] first element should be removed
    @Default([]) List<WeatherModel> weathers,
    @Default(WindModel.zero) WindModel wind,
  }) = _WeatherCubitState;
  const WeatherCubitState._();
  WeatherModel get weather => weathers.firstOrNull ?? WeatherModel.initial;
}

class WeatherCubitDto {
  WeatherCubitDto(BuildContext context)
    : mechanics = context.read(),
      levelFeaturesNotifier = context.read(),
      statesStatusesCubit = context.read();
  final StatesStatusesCubit statesStatusesCubit;
  final LevelFeaturesNotifier levelFeaturesNotifier;
  final MechanicsCollection mechanics;
}

class WeatherCubit extends Cubit<WeatherCubitState>
    implements WorldTickConsumable {
  WeatherCubit(BuildContext context)
    : dto = WeatherCubitDto(context),
      super(const WeatherCubitState());
  final WeatherCubitDto dto;
  WeatherMechanics get mechanics => dto.mechanics.weather;
  @override
  void onConsumeTickEvent() => _runWeatherTick();

  /// Call this method on game.update
  void _runWeatherTick() {
    final oldWeather = state.weather;
    final (:weather, :isCompleted) = oldWeather.decreaseDuration();
    if (isCompleted) {
      nextWeather();
    } else {
      final updatedWeathers = [...state.weathers]
        ..removeAt(0)
        ..insert(0, weather);
      emit(state.copyWith(weathers: updatedWeathers));
    }
  }

  /// use to switch weather forcefully
  void nextWeather() {
    if (state.weathers.length <= 2) {
      _generateWeather(oldWeathers: state.weathers);
      _generateWindForce();
    } else {
      final updatedWeathers = [...state.weathers]..removeAt(0);
      if (kDebugMode) print({'weather switched to': updatedWeathers.first});
      emit(state.copyWith(weathers: updatedWeathers));
      _generateWindForce();
    }
  }

  void regenerateWeather({WindDirection? windDirection}) {
    _generateWeather(oldWeathers: [], forcedWindDirection: windDirection);
    if (kDebugMode) print({'weathers generated': state.weathers});
  }

  void loadWeather({
    List<WeatherModel> weathers = const [],
    WindModel wind = WindModel.zero,
  }) {
    if (weathers.isEmpty) {
      _generateWeather(oldWeathers: []);
    } else {
      emit(state.copyWith(weathers: weathers, wind: wind));
    }
    if (kDebugMode) print({'weathers loaded': state.weathers});
  }

  void _generateWeather({
    required List<WeatherModel> oldWeathers,
    WindDirection? forcedWindDirection,
  }) {
    final newWeathers = mechanics.generateWeather(
      isWindDirectionChangeEnabled:
          dto.levelFeaturesNotifier.features.isWindDirectionChangeEnabled,
      oldWindDirection:
          forcedWindDirection ??
          (oldWeathers.isEmpty ? state.weather : oldWeathers.last)
              .windDirection,
    );
    emit(state.copyWith(weathers: newWeathers));
    _generateWindForce();
    if (kDebugMode) print({'weathers generated': state.weathers});
  }

  var _previousHeightInTiles = 0;
  Offset? _currentWindOffsetCache;

  Offset generateWindForce({required int heightInTiles}) {
    int heightDelta = _previousHeightInTiles - heightInTiles;
    if (heightDelta < 0) heightDelta *= -1;

    /// change wind if there is a change
    /// in height tiles more then 2
    if (heightDelta > 2) {
      _previousHeightInTiles = heightInTiles;
      _generateWindForce();
    }
    return _currentWindOffsetCache ??= state.wind.force.toOffset();
  }

  void _generateWindForce() {
    final windForce = dto.mechanics.weather.getWindByWeather(
      weather: state.weather,
      heightInTiles: _previousHeightInTiles,
    );
    emit(state.copyWith(wind: windForce));
    _currentWindOffsetCache = null;
  }
}
