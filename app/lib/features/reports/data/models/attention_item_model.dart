import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/attention_item.dart';

part 'attention_item_model.freezed.dart';
part 'attention_item_model.g.dart';

@freezed
class AttentionItemModel with _$AttentionItemModel {
  const factory AttentionItemModel({
    required String type,
    required String title,
    required String description,
    required String severity,
    @JsonKey(name: 'related_id') String? relatedId,
    @JsonKey(name: 'action_url') String? actionUrl,
  }) = _AttentionItemModel;

  factory AttentionItemModel.fromJson(Map<String, dynamic> json) =>
      _$AttentionItemModelFromJson(json);

  const AttentionItemModel._();

  AttentionItem toDomain() => AttentionItem(
        type: type,
        title: title,
        description: description,
        severity: severity,
        relatedId: relatedId,
        actionUrl: actionUrl,
      );
}
