import '../../../../core/api/api_client.dart';
import '../../../../core/error/exceptions.dart';
import '../models/skill_model.dart';

abstract class SkillRemoteDataSource {
  Future<List<MicroSkillModel>> getSkillLibrary();
  Future<MicroSkillModel> getSkillById(String skillId);
  Future<void> logSkillAttempt(String childId, SkillAttemptRecordModel attempt);
  Future<List<SkillAttemptRecordModel>> getAttemptHistory(String childId, String skillId);
}

class SkillRemoteDataSourceImpl implements SkillRemoteDataSource {
  final ApiClient apiClient;

  SkillRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<MicroSkillModel>> getSkillLibrary() async {
    try {
      return _getMockSkillLibrary();
    } catch (e) {
      throw ServerException('Failed to get skill library: $e');
    }
  }

  @override
  Future<MicroSkillModel> getSkillById(String skillId) async {
    try {
      final library = await getSkillLibrary();
      return library.firstWhere((s) => s.id == skillId);
    } catch (e) {
      throw ServerException('Failed to get skill: $e');
    }
  }

  @override
  Future<void> logSkillAttempt(String childId, SkillAttemptRecordModel attempt) async {
    try {
      // TODO: Implement when backend endpoint is ready
    } catch (e) {
      throw ServerException('Failed to log skill attempt: $e');
    }
  }

  @override
  Future<List<SkillAttemptRecordModel>> getAttemptHistory(String childId, String skillId) async {
    try {
      return [];
    } catch (e) {
      throw ServerException('Failed to get attempt history: $e');
    }
  }

  List<MicroSkillModel> _getMockSkillLibrary() {
    return [
      const MicroSkillModel(
        id: 'skill_001',
        name: 'Causal Reasoning',
        description: 'Understanding cause and effect relationships',
        category: 'causal_reasoning',
        targetAge: '6-10',
        difficultyLevel: 2,
      ),
      const MicroSkillModel(
        id: 'skill_002',
        name: 'Analogical Thinking',
        description: 'Making comparisons between different situations',
        category: 'analogical_thinking',
        targetAge: '7-10',
        difficultyLevel: 3,
      ),
    ];
  }
}
