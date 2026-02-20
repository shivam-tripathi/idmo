import 'package:equatable/equatable.dart';

class VoiceTurnResponse extends Equatable {
  final String transcript;
  final String responseText;
  final String? audioBase64;
  final int sampleRate;
  final String? ttsError;
  // Agent state fields (Bug #2 fix)
  final String? messageId;
  final String? audioFormat;
  final String? mode;
  final int? energyLevel;
  final bool? shouldAssess;
  final List<String>? activeSkills;
  final Map<String, dynamic>? skillAttempted;
  final Map<String, dynamic>? safetyFlags; // Safety flags from backend

  const VoiceTurnResponse({
    required this.transcript,
    required this.responseText,
    required this.audioBase64,
    required this.sampleRate,
    this.ttsError,
    this.messageId,
    this.audioFormat,
    this.mode,
    this.energyLevel,
    this.shouldAssess,
    this.activeSkills,
    this.skillAttempted,
    this.safetyFlags,
  });

  @override
  List<Object?> get props => [
        transcript,
        responseText,
        audioBase64,
        sampleRate,
        ttsError,
        messageId,
        audioFormat,
        mode,
        energyLevel,
        shouldAssess,
        activeSkills,
        skillAttempted,
        safetyFlags,
      ];
}
