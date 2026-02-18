import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/highlight.dart';
import '../../../../core/utils/date_time_utils.dart';

part 'highlight_model.freezed.dart';
part 'highlight_model.g.dart';

@freezed
class HighlightModel with _$HighlightModel {
  const factory HighlightModel({
    required String type,
    required String title,
    required String description,
    required String icon,
    required DateTime timestamp,
    @JsonKey(name: 'related_id') String? relatedId,
  }) = _HighlightModel;

  factory HighlightModel.fromJson(Map<String, dynamic> json) =>
      _$HighlightModelFromJson(json);

  const HighlightModel._();

  Highlight toDomain() => Highlight(
        type: type,
        title: title,
        description: description,
        icon: icon,
        timestamp: utcToLocal(timestamp),
        relatedId: relatedId,
      );
}
