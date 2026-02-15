import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'core/utils/logger.dart';

// Core
import 'core/api/api_client.dart';
import 'core/api/websocket_client.dart';
import 'core/network/network_info.dart';
import 'core/network/network_info_impl.dart';

// Conversation
import 'features/conversation/data/datasources/conversation_local_data_source.dart';
import 'features/conversation/data/datasources/conversation_remote_data_source.dart';
import 'features/conversation/data/repositories/conversation_repository_impl.dart';
import 'features/conversation/domain/repositories/conversation_repository.dart';
import 'features/conversation/domain/usecases/create_session.dart';
import 'features/conversation/domain/usecases/load_history.dart';
import 'features/conversation/domain/usecases/send_message.dart';
import 'features/conversation/domain/usecases/send_voice_turn.dart';
import 'features/conversation/presentation/bloc/conversation_bloc.dart';

// Profile
import 'features/profile/data/datasources/profile_local_data_source.dart';
import 'features/profile/data/datasources/profile_remote_data_source.dart';
import 'features/profile/data/repositories/profile_repository_impl.dart';
import 'features/profile/domain/repositories/profile_repository.dart';
import 'features/profile/domain/usecases/load_profile.dart';

// Skills
import 'features/skills/data/datasources/skill_local_data_source.dart';
import 'features/skills/data/datasources/skill_remote_data_source.dart';
import 'features/skills/data/repositories/skill_repository_impl.dart';
import 'features/skills/domain/repositories/skill_repository.dart';

// Characters
import 'features/characters/data/datasources/character_remote_data_source.dart';
import 'features/characters/data/datasources/character_local_data_source.dart';
import 'features/characters/data/repositories/character_repository_impl.dart';
import 'features/characters/domain/repositories/character_repository.dart';
import 'features/characters/domain/usecases/get_all_characters.dart';
import 'features/characters/domain/usecases/select_character.dart';
import 'features/characters/presentation/bloc/character_bloc.dart';

// Storage
import 'core/storage/audio_storage_service.dart';
import 'core/storage/local_audio_storage_service.dart';

// Auth
import 'features/auth/data/datasources/auth_local_data_source.dart';
import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'core/api/auth_interceptor.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  AppLogger.d('Registering external dependencies...');
  // Core - External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(sharedPreferences);
  sl.registerLazySingleton<Connectivity>(() => Connectivity());
  sl.registerLazySingleton<GoogleSignIn>(() => GoogleSignIn());

  AppLogger.d('Registering core network services...');
  // Core - Network & API
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(sharedPreferences: sl()),
  );
  
  sl.registerLazySingleton<AuthInterceptor>(() => AuthInterceptor(localDataSource: sl()));

  sl.registerLazySingleton<ApiClient>(() => ApiClient(authInterceptor: sl()));
  
  sl.registerLazySingleton<WebSocketClient>(() => WebSocketClient());
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));

  AppLogger.d('Registering storage services...');
  // Core - Storage
  sl.registerLazySingleton<AudioStorageService>(
    () => LocalAudioStorageService(),
  );

  AppLogger.d('Registering Conversation feature...');
  // Conversation Feature
  sl.registerLazySingleton<ConversationRemoteDataSource>(
    () => ConversationRemoteDataSourceImpl(
      apiClient: sl(),
      webSocketClient: sl(),
      authLocalDataSource: sl(),
    ),
  );
  sl.registerLazySingleton<ConversationLocalDataSource>(
    () => ConversationLocalDataSourceImpl(sharedPreferences: sl()),
  );
  sl.registerLazySingleton<ConversationRepository>(
    () => ConversationRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  sl.registerLazySingleton(() => CreateSessionUseCase(sl()));
  sl.registerLazySingleton(() => LoadHistoryUseCase(sl()));
  sl.registerLazySingleton(() => SendVoiceTurnUseCase(sl()));
  sl.registerLazySingleton(() => SendMessageUseCase(sl()));

  // Bloc (Factory for fresh instance per screen)
  sl.registerFactory(() => ConversationBloc(
        createSession: sl(),
        sendMessage: sl(),
        loadHistory: sl(),
      ));

  AppLogger.d('Registering Profile and Skills features...');
  // Profile Feature
  sl.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<ProfileLocalDataSource>(
    () => ProfileLocalDataSourceImpl(sharedPreferences: sl()),
  );
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  sl.registerLazySingleton(() => LoadProfileUseCase(sl()));

  // Skills Feature
  sl.registerLazySingleton<SkillRemoteDataSource>(
    () => SkillRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<SkillLocalDataSource>(
    () => SkillLocalDataSourceImpl(sharedPreferences: sl()),
  );
  sl.registerLazySingleton<SkillRepository>(
    () => SkillRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  AppLogger.d('Registering Characters feature...');
  // Characters Feature
  sl.registerLazySingleton<CharacterRemoteDataSource>(
    () => CharacterRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<CharacterLocalDataSource>(
    () => CharacterLocalDataSourceImpl(sharedPreferences: sl()),
  );
  sl.registerLazySingleton<CharacterRepository>(
    () => CharacterRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  sl.registerLazySingleton(() => GetAllCharacters(sl()));
  sl.registerLazySingleton(() => SelectCharacter(sl()));

  // Bloc (Factory for fresh instance per screen)
  sl.registerFactory(() => CharacterBloc(
        getAllCharacters: sl(),
        selectCharacter: sl(),
        characterRepository: sl(),
      ));

  AppLogger.d('Registering Auth feature...');
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
      googleSignIn: sl(),
    ),
  );
  sl.registerFactory(() => AuthBloc(authRepository: sl()));
}
