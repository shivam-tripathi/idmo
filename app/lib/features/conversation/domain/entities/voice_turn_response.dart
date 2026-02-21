import 'package:equatable/equatable.dart';

class VoiceTurnResponse extends Equatable {
  final String transcript;
  final String responseText;
  final String? audioBase64;
  final int sampleRate;
  final String? ttsError;
  final WordAlignment? alignment;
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

  @override
  List<Object?> get props => [
        transcript,
        responseText,
        audioBase64,
        sampleRate,
        ttsError,
        alignment,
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

class WordAlignment extends Equatable {
  final List<String> words;
  final List<int> startTimesMs;
  final List<int> endTimesMs;

  const WordAlignment({
    required this.words,
    required this.startTimesMs,
    required this.endTimesMs,
  });

  @override
  List<Object?> get props => [words, startTimesMs, endTimesMs];
}
