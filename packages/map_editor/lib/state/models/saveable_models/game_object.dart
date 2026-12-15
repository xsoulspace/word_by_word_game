// ignore_for_file: invalid_annotation_target

part of 'saveable_models.dart';

@Freezed(equal: false, fromJson: false, toJson: false)
abstract class Gid with _$Gid, Equatable {
  @JsonSerializable()
  const factory Gid({required String value}) = _Gid;
  const Gid._();
  factory Gid.fromJson(String json) => Gid(value: json);
  factory Gid.create() => Gid(value: IdCreator.create());
  static const empty = Gid(value: '');
  bool get isEmpty => value.isEmpty;
  String toJson() => value;
  @override
  List<Object?> get props => [value];
}
