import 'package:json_annotation/json_annotation.dart';

part 'support_request_model.g.dart';

@JsonSerializable()
class SupportRequestModel {
  final String subject;
  final String message;
  final String? email;

  const SupportRequestModel({
    required this.subject,
    required this.message,
    this.email,
  });

  factory SupportRequestModel.fromJson(Map<String, dynamic> json) =>
      _$SupportRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$SupportRequestModelToJson(this);
}
