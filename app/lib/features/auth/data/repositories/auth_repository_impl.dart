import 'package:dartz/dartz.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../profile/domain/entities/child_profile.dart';
import '../../domain/entities/auth_token.dart';
import '../../domain/entities/parent.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/auth_token_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;
  final NetworkInfo networkInfo;
  final GoogleSignIn googleSignIn;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
    required this.googleSignIn,
  });

  @override
  Future<Either<Failure, AuthToken>> register({
    required String email,
    required String password,
    required String name,
    String relationship = 'parent',
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final tokenModel = await remoteDataSource.register(
          email: email,
          password: password,
          name: name,
          relationship: relationship,
        );
        await localDataSource.cacheAuthToken(tokenModel);
        return Right(tokenModel.toDomain());
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, AuthToken>> login({
    required String email,
    required String password,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final tokenModel = await remoteDataSource.login(
          email: email,
          password: password,
        );
        await localDataSource.cacheAuthToken(tokenModel);
        return Right(tokenModel.toDomain());
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, AuthToken>> loginWithGoogle() async {
    if (await networkInfo.isConnected) {
      try {
        final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
        if (googleUser == null) {
          return Left(ServerFailure(message: 'Google Sign-In cancelled'));
        }

        final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
        final String? idToken = googleAuth.idToken;

        if (idToken == null) {
          return Left(ServerFailure(message: 'Failed to get Google ID Token'));
        }

        final tokenModel = await remoteDataSource.loginWithGoogle(idToken);
        await localDataSource.cacheAuthToken(tokenModel);
        return Right(tokenModel.toDomain());
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      if (await networkInfo.isConnected) {
        final tokenModel = await localDataSource.getLastAuthToken();
        if (tokenModel != null) {
          await remoteDataSource.logout(tokenModel.refreshToken);
        }
      }
      await localDataSource.clearAuthToken();
      await localDataSource.clearSelectedChildId();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Parent>> getCurrentParent() async {
    if (await networkInfo.isConnected) {
      try {
        final parentModel = await remoteDataSource.getCurrentParent();
        return Right(parentModel.toDomain());
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, AuthToken>> refreshToken(String refreshToken) async {
    if (await networkInfo.isConnected) {
      try {
        final tokenModel = await remoteDataSource.refreshToken(refreshToken);
        await localDataSource.cacheAuthToken(tokenModel);
        return Right(tokenModel.toDomain());
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, String>> createChild({
    required String childId,
    required String name,
    required int age,
    required List<String> interests,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final id = await remoteDataSource.createChild(
          childId: childId,
          name: name,
          age: age,
          interests: interests,
        );
        return Right(id);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, List<ChildProfile>>> getChildren() async {
    if (await networkInfo.isConnected) {
      try {
        final models = await remoteDataSource.listChildren();
        return Right(models.map((m) => m.toDomain()).toList());
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, void>> setSelectedChildId(String childId) async {
    try {
      await localDataSource.cacheSelectedChildId(childId);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, String?>> getSelectedChildId() async {
    try {
      final id = await localDataSource.getSelectedChildId();
      return Right(id);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }
}
