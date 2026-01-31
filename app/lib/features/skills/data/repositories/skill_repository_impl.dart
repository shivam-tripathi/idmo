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
  Future<Either<Failure, List<MicroSkill>>> getSkillLibrary() async {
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
  Future<Either<Failure, MicroSkill>> getSkillById(String skillId) async {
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
  Future<Either<Failure, Unit>> logSkillAttempt(String childId, SkillAttemptRecord attempt) async {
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
    
    return const Right(unit);
  }

  @override
  Future<Either<Failure, List<SkillAttemptRecord>>> getAttemptHistory(String childId, String skillId) async {
    if (await networkInfo.isConnected) {
      try {
        final remoteAttempts = await remoteDataSource.getAttemptHistory(childId, skillId);
        return Right(remoteAttempts.map((a) => a.toDomain()).toList());
      } on ServerException {
        // Fall back to cache
      }
    }

    try {
      final cachedAttempts = await localDataSource.getCachedAttempts(childId, skillId);
      return Right(cachedAttempts.map((a) => a.toDomain()).toList());
    } on CacheException catch (e) {
      return Left(SkillFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<MicroSkill>>> getActiveSkills(String childId) async {
    return const Right([]);
  }
}
