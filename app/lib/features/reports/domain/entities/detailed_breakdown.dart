import 'package:equatable/equatable.dart';
import '../../../dashboard/domain/entities/session_summary.dart';

class DetailedBreakdown extends Equatable {
  final List<SessionSummary> sessions;
  final Map<String, dynamic> skillBreakdown;
  final Map<String, dynamic> trackProgress;

  const DetailedBreakdown({
    required this.sessions,
    required this.skillBreakdown,
    required this.trackProgress,
  });

  @override
  List<Object?> get props => [
        sessions,
        skillBreakdown,
        trackProgress,
      ];
}
