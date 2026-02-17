// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'support_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SupportRequestModel _$SupportRequestModelFromJson(Map<String, dynamic> json) =>
    SupportRequestModel(
      subject: json['subject'] as String,
      message: json['message'] as String,
      email: json['email'] as String?,
    );

Map<String, dynamic> _$SupportRequestModelToJson(
        SupportRequestModel instance) =>
    <String, dynamic>{
      'subject': instance.subject,
      'message': instance.message,
      'email': instance.email,
    };
