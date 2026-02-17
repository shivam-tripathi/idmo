// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'faq_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FaqItemModel _$FaqItemModelFromJson(Map<String, dynamic> json) => FaqItemModel(
      id: json['id'] as String,
      category: json['category'] as String,
      question: json['question'] as String,
      answer: json['answer'] as String,
      displayOrder: (json['display_order'] as num).toInt(),
    );

Map<String, dynamic> _$FaqItemModelToJson(FaqItemModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'category': instance.category,
      'question': instance.question,
      'answer': instance.answer,
      'display_order': instance.displayOrder,
    };
