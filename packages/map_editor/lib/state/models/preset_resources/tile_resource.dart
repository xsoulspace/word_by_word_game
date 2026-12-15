part of 'preset_resources.dart';

/// Can be name of file or name of folder with animation
/// Fot example: ABC or DC, etc
///
/// Usually this string created by
/// [CellTileModel.tileNeighbours.map((final e) => e.value).join()]
typedef SpriteCode = String;

@freezed
abstract class PresetTileResource with _$PresetTileResource {
  const factory PresetTileResource({
    required PresetTileModel tile,
    @Default({}) Map<TileBehaviourType, AnimationEntryModel> behaviourPaths,
    @Default({}) Map<SpriteCode, AnimationEntryModel> directionalPaths,
  }) = _PresetTileResource;
  const PresetTileResource._();
  factory PresetTileResource.fromTile({
    required PresetTileModel tile,
    required ResourcesLoader resourcesLoader,
    required TilesetConfigModel tilesetConfig,
  }) {
    final behaviourPaths = resourcesLoader.getPathsForPresetCharacterGraphics(
      tile: tile,
      tilesetConfig: tilesetConfig,
    );
    final directionalPaths = resourcesLoader
        .getPathsForPresetDirectionalGraphics(
          tile: tile,
          tilesetConfig: tilesetConfig,
        );
    return PresetTileResource(
      tile: tile,
      behaviourPaths: behaviourPaths,
      directionalPaths: directionalPaths,
    );
  }

  Future<void> loadToCache({required Images images}) => Future.wait([
    images.loadAll(behaviourPaths.values.expand((e) => e.framesPaths).toList()),
    images.loadAll(
      directionalPaths.values.expand((e) => e.framesPaths).toList(),
    ),
  ]);

  TileId get id => tile.id;
}
