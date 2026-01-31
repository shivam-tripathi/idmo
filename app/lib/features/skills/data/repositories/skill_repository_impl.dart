import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/skill.dart';
import '../../domain/repositories/skill_repository.dart';
import '../datasources/skill_local_data_source.dart';
import '../datasources/skill_remote_data_source.dart';
import '../models/skill_model.dart';

class SkillRepositoryImpl implements SkillRepository {
  final SkillRemoteDataSource remoteDataSource;
  final SkillLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  SkillRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<MicroSkill>>> getAllSkills() async {
    try {
      final cachedSkills = await localDataSource.getCachedSkillLibrary();
      if (cachedSkills.isNotEmpty) {
        return Right(cachedSkills.map((s) => s.toDomain()).toList());
      }
    } on CacheException {
      // No cache
    }

    if (await networkInfo.isConnected) {
      try {
        final remoteSkills = await remoteDataSource.getSkillLibrary();
        await localDataSource.cacheSkillLibrary(remoteSkills);
        return Right(remoteSkills.map((s) => s.toDomain()).toList());
      } on ServerException catch (e) {
        return Left(SkillFailure(e.message));
      }
    } else {
      return const Left(SkillFailure('No internet and no cached skill library'));
    }
  }

  @override
  Future<Either<Failure, MicroSkill>> getSkill(String skillId) async {
    try {
      try {
        final cachedSkills = await localDataSource.getCachedSkillLibrary();
        final skill = cachedSkills.firstWhere((s) => s.id == skillId);
        return Right(skill.toDomain());
      } catch (_) {
        if (await networkInfo.isConnected) {
          final remoteSkill = await remoteDataSource.getSkillById(skillId);
          return Right(remoteSkill.toDomain());
        } else {
          return const Left(SkillFailure('Skill not found'));
        }
      }
    } on ServerException catch (e) {
      return Left(SkillFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<MicroSkill>>> getSkillsByCategory(
    SkillCategory category,
  ) async {
    final allSkillsResult = await getAllSkills();
    return allSkillsResult.fold(
      (failure) => Left(failure),
      (skills) => Right(skills.where((s) => s.category == category).toList()),
    );
  }

  @override
  Future<Either<Failure, SkillAttemptRecord>> recordAttempt({
    required String childId,
    required String skillId,
    required AssessmentCategory category,
    required double confidence,
    required String evidence,
  }) async {
    // Get skill name
    String skillName = 'Unknown';
    final skillResult = await getSkill(skillId);
    skillResult.fold(
      (_) {},
      (skill) => skillName = skill.name,
    );

    final attempt = SkillAttemptRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      skillId: skillId,
      skillName: skillName,
      childId: childId,
      timestamp: DateTime.now(),
      category: category,
      score: _categoryToScore(category),
      confidence: confidence,
      evidence: evidence,
      shouldUpdateLedger: confidence >= 0.7,
    );

    final attemptModel = SkillAttemptRecordModel.fromDomain(attempt);
    
    try {
      await localDataSource.cacheAttempt(childId, attemptModel);
    } on CacheException catch (e) {
      return Left(SkillFailure('Failed to cache attempt: ${e.message}'));
    }

    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.logSkillAttempt(childId, attemptModel);
      } on ServerException {
        // Cached locally, remote failed - acceptable
      }
    }
    
    return Right(attempt);
  }

  double _categoryToScore(AssessmentCategory category) {
    switch (category) {
      case AssessmentCategory.refusal:
        return 0.0;
      case AssessmentCategory.scaffolded:
        return 0.4;
      case AssessmentCategory.independent:
        return 0.7;
      case AssessmentCategory.spontaneous:
        return 1.0;
      case AssessmentCategory.uncertain:
        return 0.3;
    }
  }

  @override
  Future<Either<Failure, List<SkillAttemptRecord>>> getAttemptHistory({
    required String childId,
    String? skillId,
    int? limit,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final remoteAttempts = await remoteDataSource.getAttemptHistory(
          childId,
          skillId ?? '',
        );
        var attempts = remoteAttempts.map((a) => a.toDomain()).toList();
        if (limit != null && attempts.length > limit) {
          attempts = attempts.take(limit).toList();
        }
        return Right(attempts);
      } on ServerException {
        // Fall back to cache
      }
    }

    try {
      final cachedAttempts = await localDataSource.getCachedAttempts(
        childId, 
        skillId ?? '',
      );
      var attempts = cachedAttempts.map((a) => a.toDomain()).toList();
      if (limit != null && attempts.length > limit) {
        attempts = attempts.take(limit).toList();
      }
      return Right(attempts);
    } on CacheException catch (e) {
      return Left(SkillFailure(e.message));
    }
  }
}
