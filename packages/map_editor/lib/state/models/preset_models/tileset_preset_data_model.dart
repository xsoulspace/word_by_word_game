// ignore_for_file: invalid_annotation_target

part of 'preset_models.dart';

/// default values for autotiles
const Map<SpriteTileName, List<SpriteCode>> _nameCodes = {
  SpriteTileName.topLeft: ['BCDEF', 'CDEF', 'CDE', 'BCDE'],
  SpriteTileName.topCenter: ['CDEFG', 'CEG', 'BCDEFG', 'CDEFGH'],
  SpriteTileName.topRight: ['DEFGH', 'DEFG', 'EFG', 'EFGH'],
  SpriteTileName.middleLeft: ['ABCDE', 'ACE'],
  SpriteTileName.middleRight: ['AEFGH', 'AEG'],
  SpriteTileName.x: ['ABCDEFGH', 'ACEG'],
  SpriteTileName.bottomLeft: ['ABCDH', 'ABC', 'ABCH', 'ABCD'],
  SpriteTileName.bottomCenter: ['ABCGH', 'ACG'],
  SpriteTileName.bottomRight: ['ABFGH', 'AFGH', 'ABGH', 'AGH'],
};

@freezed
abstract class TilesetPresetDataModel with _$TilesetPresetDataModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory TilesetPresetDataModel({
    @JsonKey(
      fromJson: TilesetPresetDataModel._tilesFromJson,
      toJson: TilesetPresetDataModel._tilesToJson,
    )
    @Default({})
    Map<TileId, PresetTileModel> tiles,
    @JsonKey(
      fromJson: TilesetPresetDataModel._tilesFromJson,
      toJson: TilesetPresetDataModel._tilesToJson,
    )
    @Default({})
    Map<TileId, PresetTileModel> objects,
    @JsonKey(
      fromJson: TilesetPresetDataModel._tilesFromJson,
      toJson: TilesetPresetDataModel._tilesToJson,
    )
    @Default({})
    Map<TileId, PresetTileModel> npcs,
    @JsonKey(
      fromJson: TilesetPresetDataModel._tilesFromJson,
      toJson: TilesetPresetDataModel._tilesToJson,
    )
    @Default({})
    Map<TileId, PresetTileModel> players,
    @JsonKey(
      fromJson: TilesetPresetDataModel._tilesFromJson,
      toJson: TilesetPresetDataModel._tilesToJson,
    )
    @Default({})
    Map<TileId, PresetTileModel> other,
    @Default(_nameCodes)
    Map<SpriteTileName, List<SpriteCode>> autotileRules,
    @JsonKey(
      fromJson: LocalizedMap.fromJson,
      toJson: LocalizedMap.toJsonValueMap,
    )
    @Default(LocalizedMap.empty)
    LocalizedMap name,
    @Default(TilesetType.whiteBlack) TilesetType type,
    @Default(TilesetThemeModel.empty) TilesetThemeModel theme,
  }) = _TilesetPresetDataModel;

  factory TilesetPresetDataModel.fromJson(Map<String, dynamic> json) =>
      _$TilesetPresetDataModelFromJson(json);

  static const empty = TilesetPresetDataModel();

  static Map<TileId, PresetTileModel> _tilesFromJson(
    Map<String, dynamic> json,
  ) => json.map(
    (key, value) =>
        MapEntry(TileId.fromJson(key), PresetTileModel.fromJson(value)),
  );
  static Map<String, dynamic> _tilesToJson(
    Map<TileId, PresetTileModel> json,
  ) =>
      json.map((key, value) => MapEntry(key.value, value.toJson()));
}

enum TilesetType {
  @JsonValue('white_black')
  whiteBlack,
  @JsonValue('evening')
  evening,
}

@Freezed(fromJson: false, toJson: false)
abstract class TilesetConfigModel with _$TilesetConfigModel {
  const factory TilesetConfigModel({
    /// should be a _preset_data.json
    @Default('') String path,
  }) = _TilesetConfigModel;
  const TilesetConfigModel._();
  String get cleanPath => paths.withoutExtension(
    path.replaceAll('assets/images/', '').replaceAll('_preset_data', ''),
  );
  TilesetType get type => switch (cleanPath.split('/').last) {
    'white_black' => TilesetType.whiteBlack,
    'evening' => TilesetType.evening,
    _ => throw UnimplementedError(),
  };
  String get encodedAtlasPath => '$cleanPath.fa';
  String get decodedAtlasPath => '$cleanPath.json';
  String get folderPath => cleanPath;
  String get presetPath => path;
}

@freezed
abstract class TilesetThemeModel with _$TilesetThemeModel {
  const factory TilesetThemeModel({
    required String backgroundSkyColorHex,
  }) = _TilesetThemeModel;
  const TilesetThemeModel._();
  factory TilesetThemeModel.fromJson(Map<String, dynamic> json) =>
      _$TilesetThemeModelFromJson(json);
  static const empty = TilesetThemeModel(backgroundSkyColorHex: 'FFFFFF');
  Color get backgroundSkyColor => backgroundSkyColorHex.toColor();
}

@Freezed(toJson: false, fromJson: false)
abstract class TilesetPresetResources with _$TilesetPresetResources {
  const factory TilesetPresetResources({
    @Default(LocalizedMap.empty) LocalizedMap name,
    @Default(TilesetThemeModel.empty) TilesetThemeModel theme,
    @Default(TilesetType.whiteBlack) TilesetType type,
    @Default({}) Map<SpriteTileName, List<SpriteCode>> autotileRules,
    @Default({}) Map<TileId, PresetTileResource> tiles,
    @Default({}) Map<TileId, PresetTileResource> objects,
    @Default({}) Map<TileId, PresetTileResource> npcs,
    @Default({}) Map<TileId, PresetTileResource> players,
    @Default({}) Map<TileId, PresetTileResource> other,
  }) = _TilesetPresetResources;

  factory TilesetPresetResources.fromModel({
    required TilesetPresetDataModel data,
    required ResourcesLoader resourcesLoader,
    required TilesetConfigModel tilesetConfig,
  }) => TilesetPresetResources(
    name: data.name,
    type: data.type,
    theme: data.theme,
    autotileRules: data.autotileRules,
    tiles: data.tiles.map(
      (key, tile) => MapEntry(
        key,
        PresetTileResource.fromTile(
          tilesetConfig: tilesetConfig,
          tile: tile,
          resourcesLoader: resourcesLoader,
        ),
      ),
    ),
    objects: data.objects.map(
      (key, tile) => MapEntry(
        key,
        PresetTileResource.fromTile(
          tilesetConfig: tilesetConfig,
          tile: tile,
          resourcesLoader: resourcesLoader,
        ),
      ),
    ),
    npcs: data.npcs.map(
      (key, tile) => MapEntry(
        key,
        PresetTileResource.fromTile(
          tilesetConfig: tilesetConfig,
          tile: tile,
          resourcesLoader: resourcesLoader,
        ),
      ),
    ),
    other: data.other.map(
      (key, tile) => MapEntry(
        key,
        PresetTileResource.fromTile(
          tilesetConfig: tilesetConfig,
          tile: tile,
          resourcesLoader: resourcesLoader,
        ),
      ),
    ),
    players: data.players.map(
      (key, tile) => MapEntry(
        key,
        PresetTileResource.fromTile(
          tilesetConfig: tilesetConfig,
          tile: tile,
          resourcesLoader: resourcesLoader,
        ),
      ),
    ),
  );

  static const empty = TilesetPresetResources();
}
