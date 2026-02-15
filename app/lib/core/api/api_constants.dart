/// API configuration and constants
class ApiConstants {
  // Base URL - update this to your backend URL
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000',
  );
  
  // WebSocket URL
  static const String wsBaseUrl = String.fromEnvironment(
    'WS_BASE_URL',
    defaultValue: 'ws://localhost:8000',
  );
  
  // API Endpoints
  static const String health = '/health';
  static const String healthDetailed = '/health/detailed';
  
  // Conversation endpoints
  static const String conversationMessage = '/api/v1/conversation/message';
  static const String conversationHistory = '/api/v1/conversation/history';
  static const String conversationSession = '/api/v1/conversation/session/create';
  static const String voiceTurn = '/api/v1/voice/turn';
  
  // WebSocket endpoint
  static String conversationWebSocket(String sessionId, String childId) {
    return '/ws/conversation/$sessionId?child_id=$childId';
  }
  
  // Profile endpoints
  static const String profileBase = '/api/v1/profile';
  static String profileById(String childId) => '$profileBase/$childId';
  static String profileInterests(String childId) => '$profileBase/$childId/interests';
  static String profileSkills(String childId) => '$profileBase/$childId/skills';
  static String profileSkillById(String childId, String skillId) =>
      '$profileBase/$childId/skills/$skillId';

  // Character endpoints
  static const String characterLibrary = '/api/v1/admin/characters';
  static String characterById(String characterId) => '$characterLibrary/$characterId';
  
  // Auth endpoints
  static const String authRefresh = '/api/v1/auth/refresh';
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
  
  // Headers
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}
