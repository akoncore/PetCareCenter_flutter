import 'dart:async';

import '../../../core/api/session_events.dart';
import '../../../core/exceptions/api_exception.dart';
import '../../../core/state/safe_change_notifier.dart';
import '../model/user.dart';
import '../repository/auth_repository.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthViewModel extends SafeChangeNotifier {
  AuthViewModel(this._repository, SessionEvents sessionEvents) {
    _subscription = sessionEvents.onExpired.listen((_) => _onSessionExpired());
  }

  final AuthRepository _repository;
  late final StreamSubscription<void> _subscription;

  AuthStatus status = AuthStatus.unknown;
  User? user;
  bool isSubmitting = false;
  ApiException? error;

  /// Shown on the login screen after a forced sign-out (401).
  String? notice;

  /// Restores a stored session on app start.
  Future<void> restoreSession() async {
    try {
      user = await _repository.restoreSession();
    } on ApiException {
      user = null;
    }
    status = user == null ? AuthStatus.unauthenticated : AuthStatus.authenticated;
    notifyListeners();
  }

  Future<bool> login(String email, String password) =>
      _submit(() => _repository.login(email: email, password: password));

  Future<bool> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String role = 'owner',
    String? code,
  }) =>
      _submit(() => _repository.register(
          email: email, password: password, firstName: firstName, lastName: lastName, role: role, code: code));

  Future<bool> _submit(Future<User> Function() action) async {
    if (isSubmitting) return false;
    isSubmitting = true;
    error = null;
    notice = null;
    notifyListeners();
    try {
      user = await action();
      status = AuthStatus.authenticated;
      return true;
    } on ApiException catch (e) {
      error = e;
      return false;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    if (isSubmitting) return;
    isSubmitting = true;
    notifyListeners();
    try {
      await _repository.logout();
    } finally {
      isSubmitting = false;
      user = null;
      error = null;
      status = AuthStatus.unauthenticated;
      notifyListeners();
    }
  }

  void clearError() {
    if (error == null && notice == null) return;
    error = null;
    notice = null;
    notifyListeners();
  }

  void _onSessionExpired() {
    if (status != AuthStatus.authenticated) return;
    user = null;
    status = AuthStatus.unauthenticated;
    notice = 'Your session has expired. Please sign in again.';
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
