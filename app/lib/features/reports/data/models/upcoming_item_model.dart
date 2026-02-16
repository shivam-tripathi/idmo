import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/upcoming_item.dart';

part 'upcoming_item_model.freezed.dart';
part 'upcoming_item_model.g.dart';

@freezed
class UpcomingItemModel with _$UpcomingItemModel {
  const factory UpcomingItemModel({
    required String type,
    required String title,
    required String description,
    @JsonKey(name: 'estimated_date') DateTime? estimatedDate,
    @JsonKey(name: 'eta_sessions') int? etaSessions,
  }) = _UpcomingItemModel;

  factory UpcomingItemModel.fromJson(Map<String, dynamic> json) =>
      _$UpcomingItemModelFromJson(json);

  const UpcomingItemModel._();

  UpcomingItem toDomain() => UpcomingItem(
        type: type,
        title: title,
        description: description,
        estimatedDate: estimatedDate,
        etaSessions: etaSessions,
      );
}
