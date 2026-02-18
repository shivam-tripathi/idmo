import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/voice_turn_response.dart';

part 'voice_turn_response_model.g.dart';

@JsonSerializable()
class VoiceTurnResponseModel {
  @JsonKey(name: 'transcript')
  final String transcript;
  @JsonKey(name: 'response_text')
  final String responseText;
  @JsonKey(name: 'audio_base64')
  final String? audioBase64;
  @JsonKey(name: 'sample_rate')
  final int sampleRate;
  @JsonKey(name: 'tts_error')
  final String? ttsError;

  const VoiceTurnResponseModel({
    required this.transcript,
    required this.responseText,
    required this.audioBase64,
    required this.sampleRate,
    this.ttsError,
  });

  factory VoiceTurnResponseModel.fromJson(Map<String, dynamic> json) =>
      _$VoiceTurnResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$VoiceTurnResponseModelToJson(this);

  VoiceTurnResponse toDomain() => VoiceTurnResponse(
        transcript: transcript,
        responseText: responseText,
        audioBase64: audioBase64,
        sampleRate: sampleRate,
        ttsError: ttsError,
      );
}
