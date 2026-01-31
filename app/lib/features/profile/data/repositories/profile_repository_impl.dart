import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/child_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_local_data_source.dart';
import '../datasources/profile_remote_data_source.dart';
import '../models/child_profile_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource remoteDataSource;
  final ProfileLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  ProfileRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, ChildProfile>> getProfile(String childId) async {
    // Try cache first (local-first strategy)
    try {
      final cachedProfile = await localDataSource.getCachedProfile(childId);
      
      // If offline, return cached immediately
      if (!await networkInfo.isConnected) {
        return Right(cachedProfile.toDomain());
      }

      // If online, check if cache is stale (older than 5 minutes)
      final lastUpdate = await localDataSource.getLastProfileUpdate(childId);
      final now = DateTime.now();
      
      if (lastUpdate != null && now.difference(lastUpdate).inMinutes < 5) {
        // Cache is fresh, return it
        return Right(cachedProfile.toDomain());
      }

      // Cache is stale or doesn't exist, fetch from remote
      final remoteProfile = await remoteDataSource.getProfile(childId);
      await localDataSource.cacheProfile(remoteProfile);
      return Right(remoteProfile.toDomain());
    } on CacheException {
      // No cache, must fetch from remote
      if (await networkInfo.isConnected) {
        try {
          final remoteProfile = await remoteDataSource.getProfile(childId);
          await localDataSource.cacheProfile(remoteProfile);
          return Right(remoteProfile.toDomain());
        } on ServerException catch (e) {
          return Left(ProfileFailure(e.message));
        }
      } else {
        return const Left(ProfileFailure('No internet connection and no cached profile'));
      }
    } on ServerException catch (e) {
      // Remote fetch failed, try to return stale cache
      try {
        final cachedProfile = await localDataSource.getCachedProfile(childId);
        return Right(cachedProfile.toDomain());
      } on CacheException {
        return Left(ProfileFailure(e.message));
      }
    }
  }

  @override
  Future<Either<Failure, ChildProfile>> createProfile(ChildProfile profile) async {
    if (await networkInfo.isConnected) {
      try {
        final profileModel = ChildProfileModel.fromDomain(profile);
        final createdProfile = await remoteDataSource.createProfile(profileModel);
        await localDataSource.cacheProfile(createdProfile);
        return Right(createdProfile.toDomain());
      } on ServerException catch (e) {
        return Left(ProfileFailure(e.message));
      }
    } else {
      // Cache locally for later sync
      final profileModel = ChildProfileModel.fromDomain(profile);
      await localDataSource.cacheProfile(profileModel);
      return Right(profile);
    }
  }

  @override
  Future<Either<Failure, ChildProfile>> updateProfile(ChildProfile profile) async {
    final profileModel = ChildProfileModel.fromDomain(profile);
    
    // Always update cache immediately
    await localDataSource.cacheProfile(profileModel);

    if (await networkInfo.isConnected) {
      try {
        final updatedProfile = await remoteDataSource.updateProfile(
          profile.id,
          profileModel,
        );
        await localDataSource.cacheProfile(updatedProfile);
        return Right(updatedProfile.toDomain());
      } on ServerException catch (e) {
        // Cache update succeeded but remote failed
        return Left(ProfileFailure(e.message));
      }
    } else {
      // Offline - cache only
      return Right(profile);
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteProfile(String childId) async {
    try {
      if (await networkInfo.isConnected) {
        await remoteDataSource.deleteProfile(childId);
      }
      await localDataSource.clearProfile(childId);
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ProfileFailure(e.message));
    } on CacheException catch (e) {
      return Left(ProfileFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<Interest>>> getInterests(String childId) async {
    try {
      final profile = await getProfile(childId);
      return profile.fold(
        (failure) => Left(failure),
        (profile) => Right(profile.interests),
      );
    } catch (e) {
      return Left(ProfileFailure('Failed to get interests: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateInterests(
    String childId,
    List<Interest> interests,
  ) async {
    final interestModels = interests
        .map((i) => InterestModel.fromDomain(i))
        .toList();

    // Cache locally first
    await localDataSource.cacheInterests(childId, interestModels);

    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.updateInterests(childId, interestModels);
        return const Right(unit);
      } on ServerException catch (e) {
        return Left(ProfileFailure(e.message));
      }
    } else {
      // Offline - cached only
      return const Right(unit);
    }
  }

  @override
  Future<Either<Failure, List<SkillLedgerEntry>>> getSkillLedger(
    String childId,
  ) async {
    try {
      final profile = await getProfile(childId);
      return profile.fold(
        (failure) => Left(failure),
        (profile) => Right(profile.skillLedger),
      );
    } catch (e) {
      return Left(ProfileFailure('Failed to get skill ledger: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateSkillLedgerEntry(
    String childId,
    SkillLedgerEntry entry,
  ) async {
    final entryModel = SkillLedgerEntryModel.fromDomain(entry);

    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.updateSkillLedger(childId, entryModel);
        
        // Update cached profile
        try {
          final cachedProfile = await localDataSource.getCachedProfile(childId);
          // Profile will be refreshed on next getProfile call
        } catch (_) {
          // No cached profile, ignore
        }
        
        return const Right(unit);
      } on ServerException catch (e) {
        return Left(ProfileFailure(e.message));
      }
    } else {
      return const Left(ProfileFailure('Cannot update skill ledger offline'));
    }
  }
}
