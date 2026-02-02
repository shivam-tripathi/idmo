import 'package:equatable/equatable.dart';

class VoiceTurnResponse extends Equatable {
  final String transcript;
  final String responseText;
  final String? audioBase64;
  final int sampleRate;

  const VoiceTurnResponse({
    required this.transcript,
    required this.responseText,
    required this.audioBase64,
    required this.sampleRate,
  });

  @override
  List<Object?> get props => [transcript, responseText, audioBase64, sampleRate];
}
