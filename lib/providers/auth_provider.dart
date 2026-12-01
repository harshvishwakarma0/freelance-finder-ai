import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';

enum AuthStatus { loading, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  AuthStatus _status = AuthStatus.loading;
  User? _user;
  Map<String, dynamic>? _profile;
  String? _error;

  AuthStatus get status => _status;
  User? get user => _user;
  Map<String, dynamic>? get profile => _profile;
  String? get error => _error;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  AuthProvider() {
    _init();
  }

  void _init() {
    final session = SupabaseService.client.auth.currentSession;
    if (session != null) {
      _user = session.user;
      _status = AuthStatus.authenticated;
      _loadProfile();
    } else {
      _status = AuthStatus.unauthenticated;
    }
    // Notify after initial check so GoRouter redirect fires
    notifyListeners();

    SupabaseService.authStateChanges.listen((data) {
      final event = data.event;
      _user = data.session?.user;
      if (event == AuthChangeEvent.signedIn ||
          event == AuthChangeEvent.tokenRefreshed ||
          event == AuthChangeEvent.initialSession ||
          event == AuthChangeEvent.userUpdated) {
        if (data.session != null) {
          _status = AuthStatus.authenticated;
          _loadProfile();
        } else {
          _status = AuthStatus.unauthenticated;
          _profile = null;
          _user = null;
        }
      } else if (event == AuthChangeEvent.signedOut) {
        _status = AuthStatus.unauthenticated;
        _profile = null;
        _user = null;
      }
      notifyListeners();
    }, onError: (_) {
      // Stale/invalid refresh token — treat as signed out
      _status = AuthStatus.unauthenticated;
      _user = null;
      _profile = null;
      notifyListeners();
    });
  }

  Future<void> _loadProfile() async {
    _profile = await SupabaseService.getProfile();
    notifyListeners();
  }

  Future<String?> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    try {
      _error = null;
      await SupabaseService.signUp(
          email: email, password: password, fullName: fullName);
      return null;
    } on AuthException catch (e) {
      final msg = _mapAuthError(e.message);
      _error = msg;
      notifyListeners();
      return msg;
    } catch (e) {
      final msg = _mapNetworkError(e.toString());
      _error = msg;
      notifyListeners();
      return msg;
    }
  }

  /// Maps raw Supabase/auth error strings to user-friendly messages.
  String _mapAuthError(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('invalid login credentials') ||
        lower.contains('invalid credentials') ||
        lower.contains('wrong password') ||
        lower.contains('invalid email or password')) {
      return 'Incorrect email or password. Please try again.';
    }
    if (lower.contains('user not found') ||
        lower.contains('no user found') ||
        lower.contains('email not confirmed') && lower.contains('not found')) {
      return 'No account found with this email. Please sign up first.';
    }
    if (lower.contains('email not confirmed')) {
      return 'Please confirm your email before signing in.';
    }
    if (lower.contains('user already registered') ||
        lower.contains('already been registered')) {
      return 'An account with this email already exists. Please sign in.';
    }
    if (lower.contains('password should be at least')) {
      return 'Password must be at least 6 characters long.';
    }
    if (lower.contains('rate limit') || lower.contains('too many requests')) {
      return 'Too many attempts. Please wait a moment and try again.';
    }
    return raw;
  }

  /// Maps network/socket errors to a friendly message.
  String _mapNetworkError(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('socketexception') ||
        lower.contains('failed host lookup') ||
        lower.contains('network') ||
        lower.contains('connection refused') ||
        lower.contains('errno')) {
      return 'Network error. Please check your internet connection and try again.';
    }
    return raw;
  }

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      _error = null;
      await SupabaseService.signIn(email: email, password: password);
      return null;
    } on AuthException catch (e) {
      final msg = _mapAuthError(e.message);
      _error = msg;
      notifyListeners();
      return msg;
    } catch (e) {
      final msg = _mapNetworkError(e.toString());
      _error = msg;
      notifyListeners();
      return msg;
    }
  }

  Future<String?> signInWithGoogle() async {
    try {
      _error = null;
      await SupabaseService.signInWithGoogle();
      return null;
    } catch (e) {
      final msg = _mapNetworkError(e.toString());
      _error = msg;
      notifyListeners();
      return msg;
    }
  }

  Future<void> signOut() async {
    await SupabaseService.signOut();
  }

  Future<String?> resetPassword(String email) async {
    try {
      await SupabaseService.resetPassword(email);
      return null;
    } on AuthException catch (e) {
      return _mapAuthError(e.message);
    } catch (e) {
      return _mapNetworkError(e.toString());
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
