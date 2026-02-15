import 'package:equatable/equatable.dart';

class AcademicSnapshot extends Equatable {
  final String trackId;
  final String trackTitle;
  final String objectiveId;
  final String objectiveTitle;
  final int progressBefore;
  final int progressAfter;
  final bool masteredInSession;

  const AcademicSnapshot({
    required this.trackId,
    required this.trackTitle,
    required this.objectiveId,
    required this.objectiveTitle,
    required this.progressBefore,
    required this.progressAfter,
    required this.masteredInSession,
  });

  @override
  List<Object?> get props => [
        trackId,
        trackTitle,
        objectiveId,
        objectiveTitle,
        progressBefore,
        progressAfter,
        masteredInSession,
      ];
}
