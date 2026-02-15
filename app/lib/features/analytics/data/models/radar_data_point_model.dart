import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/radar_data_point.dart';

part 'radar_data_point_model.freezed.dart';
part 'radar_data_point_model.g.dart';

@freezed
class RadarDataPointModel with _$RadarDataPointModel {
  const factory RadarDataPointModel({
    @JsonKey(name: 'skill_id') required String skillId,
    @JsonKey(name: 'skill_name') required String skillName,
    required double value,
  }) = _RadarDataPointModel;

  factory RadarDataPointModel.fromJson(Map<String, dynamic> json) =>
      _$RadarDataPointModelFromJson(json);

  const RadarDataPointModel._();

  RadarDataPoint toDomain() => RadarDataPoint(
        skillId: skillId,
        skillName: skillName,
        value: value,
      );
}
