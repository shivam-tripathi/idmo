import 'package:equatable/equatable.dart';
import 'conversation_snippet.dart';
import 'agent_correction.dart';

class Misconception extends Equatable {
  final String id;
  final String childId;
  final String trackId;
  final String objectiveId;
  final DateTime detectedAt;
  final String description;
  final ConversationSnippet evidence;
  final AgentCorrection agentCorrection;
  final String status;
  final String? parentNotes;
  final DateTime? reviewedAt;
  final DateTime? resolutionDate;

  const Misconception({
    required this.id,
    required this.childId,
    required this.trackId,
    required this.objectiveId,
    required this.detectedAt,
    required this.description,
    required this.evidence,
    required this.agentCorrection,
    required this.status,
    this.parentNotes,
    this.reviewedAt,
    this.resolutionDate,
  });

  @override
  List<Object?> get props => [
        id,
        childId,
        trackId,
        objectiveId,
        detectedAt,
        description,
        evidence,
        agentCorrection,
        status,
        parentNotes,
        reviewedAt,
        resolutionDate,
      ];
}
