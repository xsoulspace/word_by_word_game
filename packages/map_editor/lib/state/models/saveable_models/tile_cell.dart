part of 'saveable_models.dart';

enum TileNeighbourDirection { a, b, c, d, e, f, g, h }

@Freezed(equal: false)
abstract class TileNeighbourTitle with _$TileNeighbourTitle, Equatable {
  /// please use [TileNeighbourTitle.fromDirection] instead
  const factory TileNeighbourTitle.secured({required String value}) =
      _TileNeighbourTitle;
  const TileNeighbourTitle._();
  factory TileNeighbourTitle.fromDirection(TileNeighbourDirection direction) =>
      TileNeighbourTitle.secured(value: direction.name.toUpperCase());
  factory TileNeighbourTitle.fromJson(Map<String, dynamic> json) =>
      _$TileNeighbourTitleFromJson(json);
  @override
  List<Object?> get props => [value];
}

const tilesNeighbourDirections = <TileNeighbourDirection, CellPointModel>{
  TileNeighbourDirection.a: CellPointModel(0, -1),
  TileNeighbourDirection.b: CellPointModel(1, -1),
  TileNeighbourDirection.c: CellPointModel(1, 0),
  TileNeighbourDirection.d: CellPointModel(1, 1),
  TileNeighbourDirection.e: CellPointModel(0, 1),
  TileNeighbourDirection.f: CellPointModel(-1, 1),
  TileNeighbourDirection.g: CellPointModel(-1, 0),
  TileNeighbourDirection.h: CellPointModel(-1, -1),
};

@freezed
abstract class CellDataModel with _$CellDataModel {
  const factory CellDataModel() = _CellDataModel;
  factory CellDataModel.fromJson(Map<String, dynamic> json) =>
      _$CellDataModelFromJson(json);
}

@Freezed(equal: false)
abstract class CellPointModel with _$CellPointModel, Equatable {
  const factory CellPointModel(int x, int y) = _CellPointModel;
  const CellPointModel._();
  factory CellPointModel.fromJson(Map<String, dynamic> json) =>
      _$CellPointModelFromJson(json);
  factory CellPointModel.fromPoint(math.Point<int> point) =>
      CellPointModel(point.x, point.y);
  Vector2 toVector2() => Vector2(x.toDouble(), y.toDouble());
  static const zero = CellPointModel(0, 0);
  CellPointModel operator -(CellPointModel other) =>
      CellPointModel(x - other.x, y - other.y);
  CellPointModel operator +(CellPointModel other) =>
      CellPointModel(x + other.x, y + other.y);

  @override
  List<Object?> get props => [x, y];
}

extension PointExtension on math.Point {
  CellPointModel toCellPoint() => CellPointModel(x.toInt(), y.toInt());
  Vector2 toVector2() => Vector2(x.toDouble(), y.toDouble());
}
