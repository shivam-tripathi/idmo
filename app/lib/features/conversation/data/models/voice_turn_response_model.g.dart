// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voice_turn_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VoiceTurnResponseModel _$VoiceTurnResponseModelFromJson(
        Map<String, dynamic> json) =>
    VoiceTurnResponseModel(
      transcript: json['transcript'] as String,
      responseText: json['response_text'] as String,
      audioBase64: json['audio_base64'] as String?,
      sampleRate: (json['sample_rate'] as num).toInt(),
      ttsError: json['tts_error'] as String?,
      alignment: json['alignment'] == null
          ? null
          : WordAlignmentModel.fromJson(
              json['alignment'] as Map<String, dynamic>),
      messageId: json['message_id'] as String?,
      audioFormat: json['audio_format'] as String?,
      mode: json['mode'] as String?,
      energyLevel: (json['energy_level'] as num?)?.toInt(),
      shouldAssess: json['should_assess'] as bool?,
      activeSkills: (json['active_skills'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      skillAttempted: json['skill_attempted'] as Map<String, dynamic>?,
      safetyFlags: json['safety_flags'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$VoiceTurnResponseModelToJson(
        VoiceTurnResponseModel instance) =>
    <String, dynamic>{
      'transcript': instance.transcript,
      'response_text': instance.responseText,
      'audio_base64': instance.audioBase64,
      'sample_rate': instance.sampleRate,
      'tts_error': instance.ttsError,
      'alignment': instance.alignment,
      'message_id': instance.messageId,
      'audio_format': instance.audioFormat,
      'mode': instance.mode,
      'energy_level': instance.energyLevel,
      'should_assess': instance.shouldAssess,
      'active_skills': instance.activeSkills,
      'skill_attempted': instance.skillAttempted,
      'safety_flags': instance.safetyFlags,
    };

WordAlignmentModel _$WordAlignmentModelFromJson(Map<String, dynamic> json) =>
    WordAlignmentModel(
      words: (json['words'] as List<dynamic>).map((e) => e as String).toList(),
      startTimesMs: (json['start_times_ms'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      endTimesMs: (json['end_times_ms'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
    );

Map<String, dynamic> _$WordAlignmentModelToJson(WordAlignmentModel instance) =>
    <String, dynamic>{
      'words': instance.words,
      'start_times_ms': instance.startTimesMs,
      'end_times_ms': instance.endTimesMs,
    };
