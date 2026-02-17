import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/faq_item.dart';

part 'faq_item_model.g.dart';

@JsonSerializable()
class FaqItemModel {
  final String id;
  final String category;
  final String question;
  final String answer;
  @JsonKey(name: 'display_order')
  final int displayOrder;

  const FaqItemModel({
    required this.id,
    required this.category,
    required this.question,
    required this.answer,
    required this.displayOrder,
  });

  factory FaqItemModel.fromJson(Map<String, dynamic> json) =>
      _$FaqItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$FaqItemModelToJson(this);

  /// Convert to domain entity
  FaqItem toDomain() {
    return FaqItem(
      id: id,
      category: category,
      question: question,
      answer: answer,
      displayOrder: displayOrder,
    );
  }

  /// Convert from domain entity
  factory FaqItemModel.fromDomain(FaqItem item) {
    return FaqItemModel(
      id: item.id,
      category: item.category,
      question: item.question,
      answer: item.answer,
      displayOrder: item.displayOrder,
    );
  }
}
