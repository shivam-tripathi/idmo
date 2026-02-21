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
  @JsonKey(name: 'alignment')
  final WordAlignmentModel? alignment;
  // Agent state fields (Bug #2 fix)
  @JsonKey(name: 'message_id')
  final String? messageId;
  @JsonKey(name: 'audio_format')
  final String? audioFormat;
  @JsonKey(name: 'mode')
  final String? mode;
  @JsonKey(name: 'energy_level')
  final int? energyLevel;
  @JsonKey(name: 'should_assess')
  final bool? shouldAssess;
  @JsonKey(name: 'active_skills')
  final List<String>? activeSkills;
  @JsonKey(name: 'skill_attempted')
  final Map<String, dynamic>? skillAttempted;
  @JsonKey(name: 'safety_flags')
  final Map<String, dynamic>? safetyFlags;

  const VoiceTurnResponseModel({
    required this.transcript,
    required this.responseText,
    required this.audioBase64,
    required this.sampleRate,
    this.ttsError,
    this.alignment,
    this.messageId,
    this.audioFormat,
    this.mode,
    this.energyLevel,
    this.shouldAssess,
    this.activeSkills,
    this.skillAttempted,
    this.safetyFlags,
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
        alignment: alignment?.toDomain(),
        messageId: messageId,
        audioFormat: audioFormat,
        mode: mode,
        energyLevel: energyLevel,
        shouldAssess: shouldAssess,
        activeSkills: activeSkills,
        skillAttempted: skillAttempted,
        safetyFlags: safetyFlags,
      );
}

@JsonSerializable()
class WordAlignmentModel {
  @JsonKey(name: 'words')
  final List<String> words;
  @JsonKey(name: 'start_times_ms')
  final List<int> startTimesMs;
  @JsonKey(name: 'end_times_ms')
  final List<int> endTimesMs;

  const WordAlignmentModel({
    required this.words,
    required this.startTimesMs,
    required this.endTimesMs,
  });

  factory WordAlignmentModel.fromJson(Map<String, dynamic> json) =>
      _$WordAlignmentModelFromJson(json);

  Map<String, dynamic> toJson() => _$WordAlignmentModelToJson(this);

  WordAlignment toDomain() => WordAlignment(
        words: words,
        startTimesMs: startTimesMs,
        endTimesMs: endTimesMs,
      );
}
