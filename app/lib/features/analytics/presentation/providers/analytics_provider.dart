import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/app_providers.dart';
import '../../domain/entities/cognitive_skills_overview.dart';
import '../../domain/entities/skill_detail.dart';
import '../../domain/entities/misconception.dart';
import '../../domain/entities/track_assignment.dart';
import '../../domain/usecases/get_cognitive_skills_overview.dart';
import '../../domain/usecases/get_skill_detail.dart';
import '../../domain/usecases/get_misconceptions.dart';
import '../../domain/usecases/get_misconception_detail.dart';
import '../../domain/usecases/mark_misconception_reviewed.dart';
import '../../domain/usecases/get_latest_session.dart';

// Use Case Providers

final getCognitiveSkillsOverviewUseCaseProvider = Provider<GetCognitiveSkillsOverview>((ref) {
  final repository = ref.watch(analyticsRepositoryProvider);
  return GetCognitiveSkillsOverview(repository);
});

final getSkillDetailUseCaseProvider = Provider<GetSkillDetail>((ref) {
  final repository = ref.watch(analyticsRepositoryProvider);
  return GetSkillDetail(repository);
});

final getMisconceptionsUseCaseProvider = Provider<GetMisconceptions>((ref) {
  final repository = ref.watch(analyticsRepositoryProvider);
  return GetMisconceptions(repository);
});

final getMisconceptionDetailUseCaseProvider = Provider<GetMisconceptionDetail>((ref) {
  final repository = ref.watch(analyticsRepositoryProvider);
  return GetMisconceptionDetail(repository);
});

final markMisconceptionReviewedUseCaseProvider = Provider<MarkMisconceptionReviewed>((ref) {
  final repository = ref.watch(analyticsRepositoryProvider);
  return MarkMisconceptionReviewed(repository);
});

final getLatestSessionUseCaseProvider = Provider<GetLatestSession>((ref) {
  final repository = ref.watch(analyticsRepositoryProvider);
  return GetLatestSession(repository);
});

// Data Providers

/// Cognitive Skills Overview Provider
final cognitiveSkillsOverviewProvider = FutureProvider.family<CognitiveSkillsOverview, String>(
  (ref, childId) async {
    final useCase = ref.watch(getCognitiveSkillsOverviewUseCaseProvider);
    final result = await useCase(childId);
    return result.fold(
      (failure) => throw Exception(failure.message),
      (overview) => overview,
    );
  },
);

/// Skill Detail Parameters
class SkillDetailParams {
  final String childId;
  final String skillId;

  const SkillDetailParams({
    required this.childId,
    required this.skillId,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SkillDetailParams &&
          childId == other.childId &&
          skillId == other.skillId;

  @override
  int get hashCode => childId.hashCode ^ skillId.hashCode;
}

/// Skill Detail Provider
final skillDetailProvider = FutureProvider.family<SkillDetail, SkillDetailParams>(
  (ref, params) async {
    final useCase = ref.watch(getSkillDetailUseCaseProvider);
    final result = await useCase(
      GetSkillDetailParams(
        childId: params.childId,
        skillId: params.skillId,
      ),
    );
    return result.fold(
      (failure) => throw Exception(failure.message),
      (detail) => detail,
    );
  },
);

/// Misconceptions Parameters
class MisconceptionsParams {
  final String childId;
  final String? status;
  final String? trackId;
  final int limit;

  const MisconceptionsParams({
    required this.childId,
    this.status,
    this.trackId,
    this.limit = 50,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MisconceptionsParams &&
          childId == other.childId &&
          status == other.status &&
          trackId == other.trackId &&
          limit == other.limit;

  @override
  int get hashCode =>
      childId.hashCode ^ (status?.hashCode ?? 0) ^ (trackId?.hashCode ?? 0) ^ limit.hashCode;
}

/// Misconceptions Provider
final misconceptionsProvider = FutureProvider.family<List<Misconception>, MisconceptionsParams>(
  (ref, params) async {
    final useCase = ref.watch(getMisconceptionsUseCaseProvider);
    final result = await useCase(
      GetMisconceptionsParams(
        childId: params.childId,
        status: params.status,
        trackId: params.trackId,
        limit: params.limit,
      ),
    );
    return result.fold(
      (failure) => throw Exception(failure.message),
      (misconceptions) => misconceptions,
    );
  },
);

/// Misconception Detail Parameters
class MisconceptionDetailParams {
  final String childId;
  final String misconceptionId;

  const MisconceptionDetailParams({
    required this.childId,
    required this.misconceptionId,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MisconceptionDetailParams &&
          childId == other.childId &&
          misconceptionId == other.misconceptionId;

  @override
  int get hashCode => childId.hashCode ^ misconceptionId.hashCode;
}

/// Misconception Detail Provider
final misconceptionDetailProvider = FutureProvider.family<Misconception, MisconceptionDetailParams>(
  (ref, params) async {
    final useCase = ref.watch(getMisconceptionDetailUseCaseProvider);
    final result = await useCase(
      GetMisconceptionDetailParams(
        childId: params.childId,
        misconceptionId: params.misconceptionId,
      ),
    );
    return result.fold(
      (failure) => throw Exception(failure.message),
      (misconception) => misconception,
    );
  },
);

/// Latest Session Parameters
class LatestSessionParams {
  final String childId;
  final String? characterId;

  const LatestSessionParams({
    required this.childId,
    this.characterId,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LatestSessionParams &&
          childId == other.childId &&
          characterId == other.characterId;

  @override
  int get hashCode => childId.hashCode ^ (characterId?.hashCode ?? 0);
}

/// Latest Session Provider
final latestSessionProvider = FutureProvider.family<Map<String, dynamic>, LatestSessionParams>(
  (ref, params) async {
    final useCase = ref.watch(getLatestSessionUseCaseProvider);
    final result = await useCase(
      GetLatestSessionParams(
        childId: params.childId,
        characterId: params.characterId,
      ),
    );
    return result.fold(
      (failure) => throw Exception(failure.message),
      (session) => session,
    );
  },
);

/// Track Assignments Provider
final childTrackAssignmentsListProvider = FutureProvider.family<List<TrackAssignment>, String>(
  (ref, childId) async {
    final repository = ref.watch(analyticsRepositoryProvider);
    final result = await repository.listTrackAssignments(childId);
    return result.fold(
      (failure) => throw Exception(failure.message),
      (assignments) => assignments,
    );
  },
);

/// Track Assignment Detail Parameters
class TrackAssignmentDetailParams {
  final String childId;
  final String assignmentId;

  const TrackAssignmentDetailParams({
    required this.childId,
    required this.assignmentId,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrackAssignmentDetailParams &&
          childId == other.childId &&
          assignmentId == other.assignmentId;

  @override
  int get hashCode => childId.hashCode ^ assignmentId.hashCode;
}

/// Track Assignment Detail Provider
final trackAssignmentDetailProvider = FutureProvider.family<TrackAssignment, TrackAssignmentDetailParams>(
  (ref, params) async {
    final repository = ref.watch(analyticsRepositoryProvider);
    final result = await repository.getTrackAssignmentDetail(
      params.childId,
      params.assignmentId,
    );
    return result.fold(
      (failure) => throw Exception(failure.message),
      (detail) => detail,
    );
  },
);
