# Phase 4: Data Layer - Repositories & Data Sources

**Status:** In Progress  
**Dependencies:** Phase 3 (Domain Layer)  
**Estimated Duration:** 1.5 weeks  
**Team Size:** 1-2 Flutter engineers

## Objectives
1. Implement repository pattern with local + remote data sources
2. Create data models (DTOs) for serialization
3. Implement caching strategy (local-first)
4. Add PII redaction pipeline
5. Handle network connectivity gracefully
6. Map data models to domain entities

## Remaining Work (as of Feb 1, 2026)
- Backend: enforce retention_days TTL updates on existing turns
- Backend: export endpoints for session history + summary (admin/audit)
- Backend: improve redaction rules and versioned redaction migration support
- Backend: expose child/session counts + memory policy audit endpoint
- Backend: add tests for persistence + memory policy + redaction behavior
- App: add UI/API integration for memory policy endpoints

## Architecture

```
Repository (Interface - from Domain)
    ↓
RepositoryImpl (Concrete - in Data)
    ↓
    ├─→ LocalDataSource (SharedPreferences/Hive)
    └─→ RemoteDataSource (HTTP/WebSocket API)
```

## Task Breakdown

### 4.1 Data Models (DTOs)

```dart
// lib/features/child_profile/data/models/child_model.dart
import 'package:idmo_app/features/child_profile/domain/entities/child.dart';

class ChildModel {
  final String id;
  final String nickname;
  final int ageYears;
  final InterestGraphModel interestGraph;
  final SkillLedgerModel skillLedger;
  // ... other fields

  ChildModel({required this.id, ...});

  // JSON serialization
  factory ChildModel.fromJson(Map<String, dynamic> json) {
    return ChildModel(
      id: json['child_id'],
      nickname: json['nickname'],
      ageYears: json['age_years'],
      interestGraph: InterestGraphModel.fromJson(json['interest_graph']),
      skillLedger: SkillLedgerModel.fromJson(json['skill_ledger']),
      // ...
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'child_id': id,
      'nickname': nickname,
      'age_years': ageYears,
      'interest_graph': interestGraph.toJson(),
      // ...
    };
  }

  // Map to domain entity
  Child toDomain() {
    return Child(
      id: id,
      nickname: nickname,
      ageYears: ageYears,
      interestGraph: interestGraph.toDomain(),
      skillLedger: skillLedger.toDomain(),
      // ...
    );
  }

  // Create from domain entity
  factory ChildModel.fromDomain(Child child) {
    return ChildModel(
      id: child.id,
      nickname: child.nickname,
      ageYears: child.ageYears,
      // ...
    );
  }
}
```

### 4.2 Local Data Source (SharedPreferences)

```dart
// lib/features/child_profile/data/datasources/child_local_datasource.dart
abstract class ChildLocalDataSource {
  Future<ChildModel> getCachedChild(String childId);
  Future<void> cacheChild(ChildModel child);
  Future<void> clearCache(String childId);
}

class ChildLocalDataSourceImpl implements ChildLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String CACHED_CHILD_PREFIX = 'CACHED_CHILD_';

  ChildLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<ChildModel> getCachedChild(String childId) async {
    final jsonString = sharedPreferences.getString('$CACHED_CHILD_PREFIX$childId');
    if (jsonString != null) {
      return ChildModel.fromJson(json.decode(jsonString));
    } else {
      throw CacheException('No cached child found');
    }
  }

  @override
  Future<void> cacheChild(ChildModel child) async {
    await sharedPreferences.setString(
      '$CACHED_CHILD_PREFIX${child.id}',
      json.encode(child.toJson()),
    );
  }

  @override
  Future<void> clearCache(String childId) async {
    await sharedPreferences.remove('$CACHED_CHILD_PREFIX$childId');
  }
}
```

### 4.3 Remote Data Source (HTTP/WebSocket)

```dart
// lib/features/child_profile/data/datasources/child_remote_datasource.dart
abstract class ChildRemoteDataSource {
  Future<ChildModel> getChild(String childId);
  Future<ChildModel> updateInterests(String childId, List<String> interests);
  Future<void> clearMemory(String childId);
}

class ChildRemoteDataSourceImpl implements ChildRemoteDataSource {
  final Dio client;
  final String baseUrl;

  ChildRemoteDataSourceImpl({required this.client, required this.baseUrl});

  @override
  Future<ChildModel> getChild(String childId) async {
    try {
      final response = await client.get('$baseUrl/api/v1/profile/$childId');
      
      if (response.statusCode == 200) {
        return ChildModel.fromJson(response.data);
      } else {
        throw ServerException('Failed to fetch child profile');
      }
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<ChildModel> updateInterests(
    String childId,
    List<String> interests,
  ) async {
    try {
      final response = await client.patch(
        '$baseUrl/api/v1/profile/$childId/interests',
        data: {'interests': interests},
      );
      
      if (response.statusCode == 200) {
        return ChildModel.fromJson(response.data);
      } else {
        throw ServerException('Failed to update interests');
      }
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}
```

### 4.4 Repository Implementation

```dart
// lib/features/child_profile/data/repositories/child_repository_impl.dart
class ChildRepositoryImpl implements ChildRepository {
  final ChildRemoteDataSource remoteDataSource;
  final ChildLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  ChildRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, Child>> getChild(String childId) async {
    // Local-first strategy
    try {
      final localChild = await localDataSource.getCachedChild(childId);
      
      // If online, sync in background
      if (await networkInfo.isConnected) {
        _syncInBackground(childId);
      }
      
      return Right(localChild.toDomain());
    } on CacheException {
      // No local cache, try remote
      if (await networkInfo.isConnected) {
        try {
          final remoteChild = await remoteDataSource.getChild(childId);
          await localDataSource.cacheChild(remoteChild);
          return Right(remoteChild.toDomain());
        } on ServerException catch (e) {
          return Left(ServerFailure(e.message));
        }
      } else {
        return Left(NetworkFailure('No internet connection'));
      }
    }
  }

  Future<void> _syncInBackground(String childId) async {
    try {
      final remoteChild = await remoteDataSource.getChild(childId);
      await localDataSource.cacheChild(remoteChild);
    } catch (e) {
      // Silent fail for background sync
    }
  }

  @override
  Future<Either<Failure, Child>> updateInterests(
    String childId,
    List<String> newInterests,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final updatedChild = await remoteDataSource.updateInterests(
          childId,
          newInterests,
        );
        await localDataSource.cacheChild(updatedChild);
        return Right(updatedChild.toDomain());
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      }
    } else {
      return Left(NetworkFailure('Cannot update without internet'));
    }
  }
}
```

### 4.5 Conversation Repository with WebSocket

```dart
// lib/features/conversation/data/repositories/conversation_repository_impl.dart
class ConversationRepositoryImpl implements ConversationRepository {
  final ConversationRemoteDataSource remoteDataSource;
  final ConversationLocalDataSource localDataSource;

  ConversationRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, ConversationSession>> createSession(
    String childId,
  ) async {
    try {
      final sessionModel = await remoteDataSource.createSession(childId);
      await localDataSource.cacheSession(sessionModel);
      return Right(sessionModel.toDomain());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Stream<Either<Failure, ConversationMessage>> streamMessages(
    String sessionId,
  ) async* {
    try {
      await for (final messageModel in remoteDataSource.connectWebSocket(sessionId)) {
        yield Right(messageModel.toDomain());
      }
    } on ServerException catch (e) {
      yield Left(ServerFailure(e.message));
    }
  }
}
```

### 4.6 PII Redaction

```dart
// lib/core/utils/pii_redactor.dart
class PIIRedactor {
  static final _ssnPattern = RegExp(r'\b\d{3}-\d{2}-\d{4}\b');
  static final _phonePattern = RegExp(r'\b\d{3}-\d{3}-\d{4}\b');
  static final _emailPattern = RegExp(r'\b[\w\.-]+@[\w\.-]+\.\w+\b');
  static final _addressPattern = RegExp(
    r'\b\d{1,5}\s\w+\s(street|st|avenue|ave|road|rd|lane|ln)\b',
    caseSensitive: false,
  );

  static String redact(String text) {
    String redacted = text;
    
    redacted = redacted.replaceAll(_ssnPattern, '[SSN_REDACTED]');
    redacted = redacted.replaceAll(_phonePattern, '[PHONE_REDACTED]');
    redacted = redacted.replaceAll(_emailPattern, '[EMAIL_REDACTED]');
    redacted = redacted.replaceAll(_addressPattern, '[ADDRESS_REDACTED]');
    
    return redacted;
  }

  static bool containsPII(String text) {
    return _ssnPattern.hasMatch(text) ||
           _phonePattern.hasMatch(text) ||
           _emailPattern.hasMatch(text) ||
           _addressPattern.hasMatch(text);
  }
}
```

## Deliverables
- [ ] Data models (DTOs) for all entities
- [ ] Local data sources (SharedPreferences)
- [ ] Remote data sources (HTTP + WebSocket)
- [ ] Repository implementations (all 4)
- [ ] Caching strategy (local-first)
- [ ] PII redaction utilities
- [ ] Network info implementation
- [ ] Unit tests for all repositories
- [ ] Integration tests for data flow

## Testing Strategy
- Mock remote data sources for unit tests
- Test caching behavior (cache hit/miss)
- Test offline scenarios
- Test PII redaction
- Test JSON serialization/deserialization

## Next Steps
Proceed to Phase 5 (Agent Orchestration) to implement subagents and MCP tools
