// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'character_mechanics.freezed.dart';
part 'character_mechanics.g.dart';

class HotAirBalloonMechanics {
  /// [Height]
  ///
  /// To calculate [height] of the hot air balloon
  /// use tiles count.
  ///
  /// For example hot air baloon is on tile -4, 15
  /// The sea level set to -10
  /// So the [height] is -10 - -4 = -6
  ///
  /// Then fix the sign:
  /// if -6 < 0 then 6
  ///
  /// Example 2
  /// hot air baloon is on tile 8, 15
  /// The sea level set to -10
  /// So the [height] is -10 - 8 = -18
  ///
  /// Then fix the sign:
  /// if -18 < 0 then 18
  ///
  /// To calculate final [height] use topLeftCellPosition
  /// to add its value to the [heigth].
  ///
  /// Height is needed to decrease some volume from
  /// the [currentVolume].
  ///
  /// [powerUsage] is how much energy can be converted to volume.
  /// [volumeIncreaseRatio] is how much volume will be increased
  /// from the [powerUsage].
  LiftForceModel calculateLiftForce({
    required ForcesConstantsModel constants,
    required BalloonLiftPowersModel balloonPowers,
    required BalloonLiftParamsModel balloonParams,
    required double height,
  }) {
    double powerUsage;
    double powerLeft = balloonPowers.power - balloonParams.powerUsage;
    if (balloonPowers.power == 0) {
      powerLeft = 0;
      powerUsage = 0;
    } else if (powerLeft < 0) {
      powerUsage = balloonParams.powerUsage - powerLeft;
      powerLeft = 0;
    } else if (balloonParams.maxPower < powerLeft) {
      powerUsage = balloonParams.powerUsage;
      powerLeft = balloonParams.maxPower;
    } else {
      powerUsage = balloonParams.powerUsage;
    }
    final increasedVolume = constants.volumeIncreaseRatio * powerUsage;
    final decreasedVolume = constants.volumeDecreaseRatio * height;

    double volume = balloonPowers.volume - decreasedVolume + increasedVolume;
    if (balloonParams.maxVolume < volume) {
      /// The volume & power is wasted.
      /// Updated values should be returned.
      volume = balloonParams.maxVolume;
    } else if (volume < 0) {
      volume = 0;
    }
    final volumeLiftForce = volume * constants.volumeToLiftRatio;
    final liftForce = volumeLiftForce - constants.gravityForce;
    // print({
    //   'powerLeft': powerLeft.toInt(),
    //   'volume': volume.toInt(),
    //   'liftForce': liftForce.toStringAsFixed(2),
    //   'decreasedVolume': decreasedVolume.toStringAsFixed(2),
    //   'increasedVolume': increasedVolume.toStringAsFixed(2),
    //   'height': height.toStringAsFixed(2),
    // });

    return LiftForceModel(
      liftPower: liftForce,
      updatedPowers: balloonPowers.copyWith(power: powerLeft, volume: volume),
    );
  }
}

@freezed
abstract class LiftForceModel with _$LiftForceModel {
  const factory LiftForceModel({
    required double liftPower,
    required BalloonLiftPowersModel updatedPowers,
  }) = _LiftForceModel;
}

@freezed
abstract class BalloonLiftPowersModel with _$BalloonLiftPowersModel {
  @JsonSerializable(explicitToJson: true)
  const factory BalloonLiftPowersModel({
    required double power,
    @Default(0) double volume,
  }) = _BalloonLiftPowersModel;
  factory BalloonLiftPowersModel.fromJson(Map<String, dynamic> json) =>
      _$BalloonLiftPowersModelFromJson(json);
  static const initial = BalloonLiftPowersModel(power: 2000);
}

@Freezed()
abstract class BalloonLiftParamsModel with _$BalloonLiftParamsModel {
  @JsonSerializable(explicitToJson: true)
  const factory BalloonLiftParamsModel({
    required double maxVolume,
    required double maxPower,
    required double powerUsage,
  }) = _BalloonLiftParamsModel;
  factory BalloonLiftParamsModel.fromJson(Map<String, dynamic> json) =>
      _$BalloonLiftParamsModelFromJson(json);
  static const initial = BalloonLiftParamsModel(
    maxVolume: 250,
    maxPower: 5000,
    powerUsage: 0,
  );
}

@Freezed()
abstract class ForcesConstantsModel with _$ForcesConstantsModel {
  @JsonSerializable(explicitToJson: true)
  const factory ForcesConstantsModel({
    required double gravityForce,
    required double volumeDecreaseRatio,
    required double volumeIncreaseRatio,
    required double volumeIncreaseRatioMax,
    required double volumeToLiftRatio,
  }) = _ForcesConstantsModel;
  static const initial = ForcesConstantsModel(
    gravityForce: 0.12,
    volumeDecreaseRatio: 0.08,
    volumeIncreaseRatio: 60,
    volumeIncreaseRatioMax: 80,
    volumeToLiftRatio: 0.001,
  );
}
