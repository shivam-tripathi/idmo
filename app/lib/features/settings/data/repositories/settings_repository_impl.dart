import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/parent_profile.dart';
import '../../domain/entities/privacy_settings.dart';
import '../../domain/entities/security_session.dart';
import '../../domain/entities/faq_item.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_data_source.dart';
import '../datasources/settings_remote_data_source.dart';
import '../models/parent_profile_model.dart';
import '../models/privacy_settings_model.dart';
import '../models/support_request_model.dart';

/// Implementation of SettingsRepository with local-first caching strategy
class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsRemoteDataSource remoteDataSource;
  final SettingsLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  // Cache expiration durations
  static const Duration _profileCacheDuration = Duration(minutes: 5);
  static const Duration _privacySettingsCacheDuration = Duration(minutes: 5);
  static const Duration _faqCacheDuration = Duration(hours: 24);

  SettingsRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, ParentProfile>> getParentProfile() async {
    return _getCachedOrRemote<ParentProfile>(
      getCached: () async {
        final model = await localDataSource.getCachedParentProfile();
        return model.toDomain();
      },
      getRemote: () async {
        final model = await remoteDataSource.getParentProfile();
        await localDataSource.cacheParentProfile(model);
        return model.toDomain();
      },
      getLastUpdate: () => localDataSource.getLastParentProfileUpdate(),
      cacheDuration: _profileCacheDuration,
    );
  }

  @override
  Future<Either<Failure, ParentProfile>> updateParentProfile(
    ParentProfile profile,
  ) async {
    return _updateWithCache<ParentProfile>(
      update: () async {
        final model = ParentProfileModel.fromDomain(profile);
        final updatedModel = await remoteDataSource.updateParentProfile(model);
        await localDataSource.cacheParentProfile(updatedModel);
        return updatedModel.toDomain();
      },
    );
  }

  @override
  Future<Either<Failure, PrivacySettings>> getPrivacySettings() async {
    return _getCachedOrRemote<PrivacySettings>(
      getCached: () async {
        final model = await localDataSource.getCachedPrivacySettings();
        return model.toDomain();
      },
      getRemote: () async {
        final model = await remoteDataSource.getPrivacySettings();
        await localDataSource.cachePrivacySettings(model);
        return model.toDomain();
      },
      getLastUpdate: () => localDataSource.getLastPrivacySettingsUpdate(),
      cacheDuration: _privacySettingsCacheDuration,
    );
  }

  @override
  Future<Either<Failure, PrivacySettings>> updatePrivacySettings(
    PrivacySettings settings,
  ) async {
    return _updateWithCache<PrivacySettings>(
      update: () async {
        final model = PrivacySettingsModel.fromDomain(settings);
        final updatedModel =
            await remoteDataSource.updatePrivacySettings(model);
        await localDataSource.cachePrivacySettings(updatedModel);
        return updatedModel.toDomain();
      },
    );
  }

  @override
  Future<Either<Failure, Unit>> deleteConversationHistory(
    String childId,
  ) async {
    return _updateWithCache<Unit>(
      update: () async {
        await remoteDataSource.deleteConversationHistory(childId);
        return unit;
      },
    );
  }

  @override
  Future<Either<Failure, Unit>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    return _updateWithCache<Unit>(
      update: () async {
        await remoteDataSource.changePassword(currentPassword, newPassword);
        return unit;
      },
    );
  }

  @override
  Future<Either<Failure, List<SecuritySession>>> getActiveSessions() async {
    // Security sessions are not cached - always fetch fresh
    return _executeRemoteCall<List<SecuritySession>>(
      call: () async {
        final models = await remoteDataSource.getActiveSessions();
        return models.map((model) => model.toDomain()).toList();
      },
    );
  }

  @override
  Future<Either<Failure, Unit>> terminateSession(String sessionId) async {
    return _updateWithCache<Unit>(
      update: () async {
        await remoteDataSource.terminateSession(sessionId);
        return unit;
      },
    );
  }

  @override
  Future<Either<Failure, List<FaqItem>>> getFaqItems() async {
    return _getCachedOrRemote<List<FaqItem>>(
      getCached: () async {
        final models = await localDataSource.getCachedFaqItems();
        return models.map((model) => model.toDomain()).toList();
      },
      getRemote: () async {
        final models = await remoteDataSource.getFaqItems();
        await localDataSource.cacheFaqItems(models);
        return models.map((model) => model.toDomain()).toList();
      },
      getLastUpdate: () => localDataSource.getLastFaqItemsUpdate(),
      cacheDuration: _faqCacheDuration,
    );
  }

  @override
  Future<Either<Failure, Unit>> submitSupportRequest({
    required String subject,
    required String message,
    String? email,
  }) async {
    return _updateWithCache<Unit>(
      update: () async {
        final request = SupportRequestModel(
          subject: subject,
          message: message,
          email: email,
        );
        await remoteDataSource.submitSupportRequest(request);
        return unit;
      },
    );
  }

  /// Generic method for getting cached data or fetching from remote
  /// Implements local-first caching strategy:
  /// 1. Check if online
  /// 2. If offline, return cached data
  /// 3. If online, check cache freshness
  /// 4. If cache is fresh, return cached data
  /// 5. If cache is stale or missing, fetch from remote and update cache
  Future<Either<Failure, T>> _getCachedOrRemote<T>({
    required Future<T> Function() getCached,
    required Future<T> Function() getRemote,
    required Future<DateTime?> Function() getLastUpdate,
    required Duration cacheDuration,
  }) async {
    try {
      final isConnected = await networkInfo.isConnected;

      if (!isConnected) {
        // Offline: return cached data
        try {
          final cachedData = await getCached();
          return Right(cachedData);
        } on CacheException catch (e) {
          return Left(NetworkFailure(
            'No internet connection and no cached data available: ${e.message}',
          ));
        }
      }

      // Online: check cache freshness
      final lastUpdate = await getLastUpdate();
      final now = DateTime.now();

      if (lastUpdate != null && now.difference(lastUpdate) < cacheDuration) {
        // Cache is fresh, return cached data
        try {
          final cachedData = await getCached();
          return Right(cachedData);
        } on CacheException {
          // Cache read failed, fetch from remote
        }
      }

      // Cache is stale or missing, fetch from remote
      try {
        final remoteData = await getRemote();
        return Right(remoteData);
      } on ServerException catch (e) {
        // Remote fetch failed, try to return cached data as fallback
        try {
          final cachedData = await getCached();
          return Right(cachedData);
        } on CacheException {
          return Left(ServerFailure(e.message));
        }
      }
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }

  /// Generic method for update operations that require network connectivity
  Future<Either<Failure, T>> _updateWithCache<T>({
    required Future<T> Function() update,
  }) async {
    try {
      final isConnected = await networkInfo.isConnected;

      if (!isConnected) {
        return const Left(NetworkFailure(
          'Cannot perform this operation while offline',
        ));
      }

      final result = await update();
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }

  /// Generic method for remote calls without caching
  Future<Either<Failure, T>> _executeRemoteCall<T>({
    required Future<T> Function() call,
  }) async {
    try {
      final isConnected = await networkInfo.isConnected;

      if (!isConnected) {
        return const Left(NetworkFailure(
          'Cannot perform this operation while offline',
        ));
      }

      final result = await call();
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }
}
