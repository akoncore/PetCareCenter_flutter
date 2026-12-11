import 'dart:async';

/// Broadcasts "the session is no longer valid" (HTTP 401) to the auth layer.
class SessionEvents {
  final StreamController<void> _expired = StreamController<void>.broadcast();

  Stream<void> get onExpired => _expired.stream;

  void expire() {
    if (!_expired.isClosed) _expired.add(null);
  }

  void dispose() => _expired.close();
}
