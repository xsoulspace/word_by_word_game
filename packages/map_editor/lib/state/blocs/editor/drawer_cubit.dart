import 'dart:async';
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flame/cache.dart';
import 'package:flame/extensions.dart';
// ignore: implementation_imports
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:map_editor/generated/assets.gen.dart';
import 'package:map_editor/state/models/models.dart';
import 'package:map_editor/state/models/preset_resources/preset_resources.dart';
import 'package:map_editor/ui/renderer/renderer.dart';
import 'package:map_editor/ui/renderer/resources_loader.dart';
import 'package:wbw_core/wbw_core.dart';
import 'package:wbw_locale/wbw_locale.dart';
import 'package:xsoulspace_foundation/xsoulspace_foundation.dart';

part 'drawer_cubit.freezed.dart';
part 'drawer_cubit_states.dart';

class DrawerCubitDto {
  DrawerCubitDto.use({required BuildContext context})
    : localDb = context.read();
  final LocalDbI localDb;
}

String get _levelsMapsPersistanceKet => 'maps_saves';

const kDrawerBuildingsLayerId = LayerModelId(value: 'buildings');

/// Base class for canvas resources
abstract base class DrawerCubit extends Cubit<DrawerCubitState> {
  DrawerCubit({
    required this.dto,
    required this.resourcesLoader,
    this.rootPath = '',
  }) : super(DrawerCubitState.empty);
  final String rootPath;
  final DrawerCubitDto dto;
  PresetTileResource? get tileToDraw => state.tileToDraw;
  set tileToDraw(PresetTileResource? data) =>
      emit(state.copyWith(tileToDraw: data));

  final ResourcesLoader resourcesLoader;
  void changeOrigin(Vector2 value) => emit(state.copyWith(origin: value));

  /// This function should be triggered before game is started to renderc
  @mustBeOverridden
  Future<void> loadInitialData();

  Future<void> prepareTilesetForLevel({required LevelModel level}) async {
    final tilesetConfig = getTilesetConfig(type: level.tilesetType);
    await loadTileset(tilesetConfig);
  }

  TilesetConfigModel getTilesetConfig({required TilesetType type}) {
    TilesetConfigModel? tilesetConfig = state.tilesetsConfigs.firstWhereOrNull(
      (config) => config.type == type,
    );
    return tilesetConfig ??= state.tilesetsConfigs.firstWhere(
      (e) => e.cleanPath.endsWith(TilesetType.whiteBlack.name),
    );
  }

  void loadTilesets() {
    final tilesetsPresetsConfigs = Assets.images.tilesets.values
        .where((e) => e.contains('preset_data.json'))
        .map((e) => TilesetConfigModel(path: e))
        .toList();
    emit(state.copyWith(tilesetsConfigs: tilesetsPresetsConfigs));
  }

  Future<void> loadResourcesData() async {
    await resourcesLoader.onLoad();
  }

  Future<void> loadTileset(TilesetConfigModel tilesetConfig) async {
    final jsonStr = await rootBundle.loadString(
      '$rootPath${tilesetConfig.presetPath}',
    );
    final json = jsonDecode(jsonStr) as Map<String, dynamic>;
    final tileData = TilesetPresetDataModel.fromJson(json);
    final tilesetResources = TilesetPresetResources.fromModel(
      data: tileData,
      resourcesLoader: resourcesLoader,
      tilesetConfig: tilesetConfig,
    );
    emit(
      state.copyWith(
        tileResources: tilesetResources,
        drawLayerId: canvasData.layers.firstOrNull?.id ?? LayerModel.empty.id,
      ),
    );
    resourcesLoader.loadTileset(
      tilesetConfig: tilesetConfig,
      tilesetResources: tilesetResources,
    );
    final images = _images;
    if (images != null) await loadCache(images: images);
  }

  Images? _images;

  /// This function should be triggered when game.onLoad happening
  Future<void> loadCache({required Images images}) async {
    images.clearCache();
    final eImages = _images ??= images;
    Future<void> load(PresetTileResource resource) =>
        resource.loadToCache(images: eImages);

    await Future.wait([
      resourcesLoader.tilesetConstants.onLoad(images: eImages),
      ...state.tileResources.tiles.values.map(load),
      ...state.tileResources.objects.values.map(load),
      ...state.tileResources.npcs.values.map(load),
      ...state.tileResources.other.values.map(load),
      ...state.tileResources.players.values.map(load),
    ]);
  }

  TilesetPresetResources get tilesPresetResources => state.tileResources;
  set tilesPresetResources(TilesetPresetResources presetResources) =>
      emit(state.copyWith(tileResources: presetResources));

  CanvasDataModel get canvasData => state.canvasData;
  set canvasData(CanvasDataModel value) =>
      emit(state.copyWith(canvasData: value));

  Map<Gid, RenderObjectModel> get objects => {
    ...canvasData.objects,
    canvasData.playerObject.id: canvasData.playerObject,
  };
  RenderObjectModel get player => canvasData.playerObject;

  set player(RenderObjectModel value) {
    canvasData = canvasData.copyWith(playerObject: value);
  }

  List<LayerModel> get layers => state.canvasData.layers;
  set layers(List<LayerModel> value) => emit(
    state.copyWith(canvasData: state.canvasData.copyWith(layers: value)),
  );
  List<TechnologyModel> get techologies => state.canvasData.technologies;
  set techologies(List<TechnologyModel> values) => emit(
    state.copyWith(canvasData: state.canvasData.copyWith(technologies: values)),
  );
}

/// Class for editing canvas data
final class EditorDrawerCubit extends DrawerCubit {
  EditorDrawerCubit({required super.dto, required super.resourcesLoader});
  final levelsMapsNotifier = ValueNotifier(<CanvasDataModel>[]);
  @override
  Future<void> close() {
    levelsMapsNotifier.dispose();
    return super.close();
  }

  @override
  Future<void> loadInitialData() async {
    await loadAllCanvasData();
    await loadResourcesData();
    loadTilesets();

    CanvasDataModel? updatedCanvasData = levelsMapsNotifier.value.firstOrNull;
    if (updatedCanvasData == null) {
      updatedCanvasData = await _createCanvasData();
      levelsMapsNotifier.value = [updatedCanvasData];
    }
    await loadCanvasData(updatedCanvasData);
    await saveData();
  }

  /// reloads the canvas data completely, with tileset
  /// resources, layers, players & objects
  Future<void> changeCurrentLevelMap(CanvasDataModel canvasData) async {
    await saveData();
    await loadCanvasData(canvasData);
  }

  Future<CanvasDataModel> _createCanvasData() async {
    /// preloading tileset config to get name and type
    final tilesetConfig = getTilesetConfig(
      type: state.tilesetsConfigs.first.type,
    );
    await loadTileset(tilesetConfig);
    return CanvasDataModel.create().copyWith(
      name: state.tileResources.name,
      tilesetType: state.tileResources.type,
    );
  }

  Future<void> addLevelMap() async {
    final newCanvasData = await _createCanvasData();
    await loadCanvasData(newCanvasData);
    await saveData();
  }

  Future<void> removeLevelMap(BuildContext context) async {
    if (levelsMapsNotifier.value.length <= 1) return;
    final shouldProceedToDelete = await showAdaptiveDialog<bool>(
      context: context,
      builder: (context) => AlertDialog.adaptive(
        title: const Text('Are you sure want to delete this level?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
        ],
      ),
    );
    if (shouldProceedToDelete == null || !shouldProceedToDelete) return;
    final canvasDatas = [...levelsMapsNotifier.value];
    final index = levelsMapsNotifier.value.indexWhere(
      (e) => e.id == canvasData.id,
    );
    canvasDatas.removeAt(index);
    levelsMapsNotifier.value = canvasDatas;
    final firstCanvasData = canvasDatas.first;
    emit(
      state.copyWith(
        canvasData: firstCanvasData,
        drawLayerId:
            firstCanvasData.layers.firstOrNull?.id ?? LayerModel.empty.id,
      ),
    );
    unawaited(saveData());
  }

  /// Changes tileset type in current canvas data
  Future<void> changeTilesetType(TilesetType type) async {
    final updatedCanvasData = canvasData.copyWith(
      tilesetType: type,
      layers: [],
    );
    await loadCanvasData(updatedCanvasData);
  }

  Future<void> loadAllCanvasData() async {
    final levelsJsons = await dto.localDb.getMapIterable(
      key: _levelsMapsPersistanceKet,
    );
    levelsMapsNotifier.value = levelsJsons
        .map(CanvasDataModel.fromJson)
        .toList();
  }

  Future<void> loadCanvasData(CanvasDataModel newCanvasData) async {
    final tilesetConfig = getTilesetConfig(type: newCanvasData.tilesetType);
    await loadTileset(tilesetConfig);

    emit(
      state.copyWith(
        canvasData: newCanvasData,
        drawLayerId:
            newCanvasData.layers.firstOrNull?.id ?? LayerModel.empty.id,
      ),
    );
  }

  Future<void> copy({required BuildContext context}) async {
    final messenger = ScaffoldMessenger.of(context);
    final cleanCanvasData = canvasData.copyWith(
      layers: canvasData.layers
          .map(
            (layer) => layer.copyWith(
              tiles: {...layer.tiles}
                ..removeWhere((key, value) => value.isEmpty),
            ),
          )
          .toList(),
    );
    final jsonMap = cleanCanvasData.toJson();
    final text = jsonEncode(jsonMap);
    await Clipboard.setData(ClipboardData(text: text));
    messenger.showMaterialBanner(
      MaterialBanner(
        content: const Text('Copied'),
        actions: [
          TextButton(
            onPressed: messenger.clearMaterialBanners,
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> paste({required BuildContext context}) async {
    final messenger = ScaffoldMessenger.of(context);
    final data = await Clipboard.getData('text/plain');
    final text = data?.text ?? '';
    if (text.isEmpty) return;
    final jsonMap = jsonDecode(text);
    canvasData = CanvasDataModel.fromJson(jsonMap);
    messenger.showMaterialBanner(
      MaterialBanner(
        content: const Text('Copied'),
        actions: [
          TextButton(
            onPressed: messenger.clearMaterialBanners,
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> saveData() async {
    final levels = [...levelsMapsNotifier.value];
    final index = levels.indexWhere((e) => e.id == canvasData.id);
    if (index < 0) {
      levels.add(canvasData);
    } else {
      levels[index] = canvasData;
    }
    final eLevels = levels.map((e) => e.toJson()).toList();
    await dto.localDb.setMapList(
      key: _levelsMapsPersistanceKet,
      value: eLevels,
    );
    levelsMapsNotifier.value = levels;
  }

  Future<void> onChangeName(LocalizedMap name) async {
    emit(state.copyWith(canvasData: state.canvasData.copyWith(name: name)));
  }

  void selectLayer({required LayerModelId? id}) {
    if (id == null) return;
    emit(state.copyWith(drawLayerId: id));
  }

  LayerModel get drawLayer => state.drawLayer;
  set drawLayer(LayerModel layer) {
    final index = layers.indexWhere((e) => e.id == layer.id);
    layers = [...state.canvasData.layers]..[index] = layer;
  }

  void createNewLayer({required String title}) {
    final layer = LayerModel(title: title, id: LayerModelId.create());
    if (drawLayer.id.isEmpty) {
      emit(state.copyWith(drawLayerId: layer.id));
    }
    layers = [...state.canvasData.layers, layer];
  }

  void deleteLayer({required LayerModel layer}) {
    final index = layers.indexWhere((e) => e.id == layer.id);
    layers = [...state.canvasData.layers]..removeAt(index);
    selectLayer(id: layers.first.id);
  }

  void reorderLayers(int oldIndex, int newIndex) {
    layers = [...layers]..reorder(oldIndex, newIndex);
  }

  void reorderTechnologies(int oldIndex, int newIndex) {
    techologies = [...techologies]..reorder(oldIndex, newIndex);
  }

  void onResetTechnology(int index) {
    final tech = techologies[index];
    techologies = techologies
      ..[index] = TechnologyModel(
        id: tech.id,
        title: LocalizedMap.fromLanguages(),
        unlockCondition: const TechnologyUnlockConditionModel(
          languageWords: {},
        ),
      );
  }

  void onTechnologyChanged(TechnologyModel technology, int index) {
    techologies = [...techologies]..[index] = technology;
  }

  void changeLayer({
    required LayerModel layer,
    required int index,
  }) {
    layers = [...state.canvasData.layers]..[index] = layer;
  }

  void addTile({required CellPointModel cell}) {
    final resourceTile = state.tileToDraw;
    if (resourceTile == null) return;
    final updatedTileCell = (drawLayer.tiles[cell] ?? CellTileModel.empty)
        .copyWith(tileId: resourceTile.id);
    drawLayer = drawLayer.copyWith(
      tiles: {...drawLayer.tiles, cell: updatedTileCell},
    );
  }

  // ignore: avoid_positional_boolean_parameters
  void onChangeIsDeleteSelection(bool isDeleteSelection) {
    emit(state.copyWith(isDeleteSelection: isDeleteSelection));
  }

  // ignore: avoid_positional_boolean_parameters
  void onChangeGravity(GravityModel gravity) {
    emit(
      state.copyWith(canvasData: state.canvasData.copyWith(gravity: gravity)),
    );
  }

  List<PresetTileResource> get objectsMenuTiles =>
      tilesPresetResources.objects.values.toList();
}
