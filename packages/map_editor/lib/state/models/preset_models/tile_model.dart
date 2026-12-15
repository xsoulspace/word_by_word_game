// ignore_for_file: invalid_annotation_target

part of 'preset_models.dart';

@immutable
@Freezed(fromJson: false, toJson: false, equal: false)
abstract class TileId with _$TileId, Equatable {
  const factory TileId({required String value}) = _TileId;
  const TileId._();
  factory TileId.fromJson(String value) => TileId(value: value);
  static const empty = TileId(value: '');
  bool get isEmpty => value.isEmpty;
  bool get isNotEmpty => value.isNotEmpty;
  String toJson() => value;
  Gid toGid() => Gid(value: value);
  static String toJsonString(TileId id) => id.value;
  @override
  List<Object?> get props => [value];
}

enum TileType {
  autotile,
  object,
  @JsonValue('player_object')
  playerObject,
}

enum DataCategoryType {
  terrain,
  marker,
  water,
  @JsonValue('plants')
  plants,
  players,
  other,
  buildings,
}

@freezed
abstract class PresetTileModel with _$PresetTileModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory PresetTileModel({
    required TileId id,
    required TileType type,
    required DataCategoryType category,
    required PresetTileGraphicsModel graphics,
    @Default(PresetTilePropertiesModel.empty)
    PresetTilePropertiesModel properties,
  }) = _PresetTileModel;
  factory PresetTileModel.fromJson(Map<String, dynamic> json) =>
      _$PresetTileModelFromJson(json);
  const PresetTileModel._();
  String get path =>
      '${type == TileType.object ? "object__" : ""}${id.value}__';
  String get xPath => '${path}x';
}

enum SpriteTileName {
  topLeft,
  topLeftSmooth,
  topLeftCorner,
  topCenter,
  topRight,
  topRightSmooth,
  topRightCorner,
  middleLeft,
  middleRight,
  x,
  bottomLeft,
  bottomCenter,
  bottomRight,
}

@freezed
abstract class PresetTilePropertiesModel with _$PresetTilePropertiesModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory PresetTilePropertiesModel({
    @Default('') String title,
    @Default('') String thumbnailPath,
    @JsonKey(
      fromJson: LocalizedMap.fromJson,
      toJson: LocalizedMap.toJsonValueMap,
    )
    @Default(LocalizedMap.empty)
    LocalizedMap description,
  }) = _PresetTilePropertiesModel;
  factory PresetTilePropertiesModel.fromJson(Map<String, dynamic> json) =>
      _$PresetTilePropertiesModelFromJson(json);
  const PresetTilePropertiesModel._();
  static const empty = PresetTilePropertiesModel();
}

enum TileGraphicsType { directional, character, standalone }

enum TileBehaviourType {
  idle,
  @JsonValue('idle_left')
  idleLeft,
  @JsonValue('idle_right')
  idleRight,
  @JsonValue('fly_left')
  flyLeft,
  @JsonValue('fly_right')
  flyRight,
}

@freezed
abstract class PresetTileGraphicsModel with _$PresetTileGraphicsModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory PresetTileGraphicsModel({
    required TileGraphicsType type,
    @Default(false) bool animated,
    @Default([]) List<TileBehaviourType> behaviours,
  }) = _PresetTileGraphicsModel;
  factory PresetTileGraphicsModel.fromJson(Map<String, dynamic> json) =>
      _$PresetTileGraphicsModelFromJson(json);
  const PresetTileGraphicsModel._();
  static const emptyCharacter = PresetTileGraphicsModel(
    type: TileGraphicsType.character,
  );
}
