import '../../../../core/api/api_client.dart';
import '../models/auth_token_model.dart';
import '../models/parent_model.dart';
import '../../../profile/data/models/child_profile_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthTokenModel> register({
    required String email,
    required String password,
    required String name,
    String relationship = 'parent',
  });

  Future<AuthTokenModel> login({
    required String email,
    required String password,
  });

  Future<AuthTokenModel> loginWithGoogle(String idToken);

  Future<AuthTokenModel> refreshToken(String refreshToken);

  Future<void> logout(String refreshToken);

  Future<ParentModel> getCurrentParent();

  Future<String> createChild({
    required String childId,
    required String name,
    required int age,
    required List<String> interests,
  });

  Future<List<ChildProfileModel>> listChildren();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;

  AuthRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<AuthTokenModel> register({
    required String email,
    required String password,
    required String name,
    String relationship = 'parent',
  }) async {
    final response = await apiClient.post(
      '/api/v1/auth/register',
      data: {
        'email': email,
        'password': password,
        'name': name,
        'relationship': relationship,
      },
    );
    return AuthTokenModel.fromJson(response.data);
  }

  @override
  Future<AuthTokenModel> login({
    required String email,
    required String password,
  }) async {
    final response = await apiClient.post(
      '/api/v1/auth/login',
      data: {
        'email': email,
        'password': password,
      },
    );
    return AuthTokenModel.fromJson(response.data);
  }

  @override
  Future<AuthTokenModel> loginWithGoogle(String idToken) async {
    final response = await apiClient.post(
      '/api/v1/auth/google',
      data: {
        'id_token': idToken,
      },
    );
    return AuthTokenModel.fromJson(response.data);
  }

  @override
  Future<AuthTokenModel> refreshToken(String refreshToken) async {
    final response = await apiClient.post(
      '/api/v1/auth/refresh',
      data: {'refresh_token': refreshToken},
    );
    return AuthTokenModel.fromJson(response.data);
  }

  @override
  Future<void> logout(String refreshToken) async {
    await apiClient.post(
      '/api/v1/auth/logout',
      data: {'refresh_token': refreshToken},
    );
  }

  @override
  Future<ParentModel> getCurrentParent() async {
    final response = await apiClient.get('/api/v1/auth/me');
    return ParentModel.fromJson(response.data);
  }

  @override
  Future<String> createChild({
    required String childId,
    required String name,
    required int age,
    required List<String> interests,
  }) async {
    final response = await apiClient.post(
      '/api/v1/children/',
      data: {
        'child_id': childId,
        'name': name,
        'age': age,
        'interests': interests,
      },
    );
    return response.data['child_id'];
  }

  @override
  Future<List<ChildProfileModel>> listChildren() async {
    final response = await apiClient.get('/api/v1/children/');
    final List<dynamic> data = response.data;
    return data.map((json) => ChildProfileModel.fromJson(json)).toList();
  }
}
