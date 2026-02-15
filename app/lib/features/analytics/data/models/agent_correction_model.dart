import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/agent_correction.dart';

part 'agent_correction_model.freezed.dart';
part 'agent_correction_model.g.dart';

@freezed
class AgentCorrectionModel with _$AgentCorrectionModel {
  const factory AgentCorrectionModel({
    required String approach,
    required String explanation,
    double? effectiveness,
  }) = _AgentCorrectionModel;

  factory AgentCorrectionModel.fromJson(Map<String, dynamic> json) =>
      _$AgentCorrectionModelFromJson(json);

  const AgentCorrectionModel._();

  AgentCorrection toDomain() => AgentCorrection(
        approach: approach,
        explanation: explanation,
        effectiveness: effectiveness,
      );
}
