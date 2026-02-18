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
    );

Map<String, dynamic> _$VoiceTurnResponseModelToJson(
        VoiceTurnResponseModel instance) =>
    <String, dynamic>{
      'transcript': instance.transcript,
      'response_text': instance.responseText,
      'audio_base64': instance.audioBase64,
      'sample_rate': instance.sampleRate,
      'tts_error': instance.ttsError,
    };
