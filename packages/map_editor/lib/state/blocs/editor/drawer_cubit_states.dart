part of 'drawer_cubit.dart';

@freezed
abstract class DrawerCubitState with _$DrawerCubitState {
  const factory DrawerCubitState({
    /// Real origin for all elements
    required Vector2 origin,
    PresetTileResource? tileToDraw,
    @Default(false) bool isDeleteSelection,
    @Default(false) bool isDeleteSelectionCompletely,
    @Default(CanvasDataModel.empty) CanvasDataModel canvasData,

    /// use to get or update layer [canvasData]
    ///
    /// shortcut - [drawLayer]
    @Default(LayerModelId.empty) LayerModelId drawLayerId,

    /// Never changable in runtime tileset, like grass, water and data
    /// to instantiate objects
    @Default(TilesetPresetResources.empty)
    TilesetPresetResources tileResources,
    @Default([]) List<TilesetConfigModel> tilesetsConfigs,
  }) = _DrawerCubitState;
  const DrawerCubitState._();
  static final empty = DrawerCubitState(origin: Vector2.zero());

  /// First cell position to calculate the grid and positions
  /// currently fitted into screen size.
  @useResult
  Vector2 getOffsetOrigin() => Vector2(
    origin.x - ((origin.x ~/ kTileDimension) * kTileDimension),
    origin.y - ((origin.y ~/ kTileDimension) * kTileDimension),
  );
  LayerModel get drawLayer {
    final layers = canvasData.layers;
    if (layers.isEmpty || (drawLayerId.isEmpty)) {
      return LayerModel.empty;
    }
    return layers.firstWhere((e) => e.id == drawLayerId);
  }
}
