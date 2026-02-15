import 'dart:async';

/// Events related to the user's session
enum SessionEvent {
  /// Session has expired (401 Unauthorized)
  expired,
  
  /// User has been logged out from elsewhere
  logout,
}

/// Global manager for session-related events
class SessionManager {
  final _controller = StreamController<SessionEvent>.broadcast();

  /// Stream of session events
  Stream<SessionEvent> get eventStream => _controller.stream;

  /// Trigger a session event
  void triggerEvent(SessionEvent event) {
    _controller.add(event);
  }

  /// Convenience method to trigger expiration
  void sessionExpired() {
    triggerEvent(SessionEvent.expired);
  }

  /// Clean up
  void dispose() {
    _controller.close();
  }
}
