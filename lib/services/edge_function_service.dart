import 'package:supabase_flutter/supabase_flutter.dart';

class EdgeFunctionService {
  static SupabaseClient get _client => Supabase.instance.client;

  /// Returns true if the current access token is expired or about to expire.
  static bool _tokenNeedsRefresh() {
    final session = _client.auth.currentSession;
    if (session == null) return false;
    // Use SDK's built-in isExpired (includes a 10-second buffer),
    // plus an extra proactive window of 50 seconds.
    if (session.isExpired) return true;
    final expiry = session.expiresAt;
    if (expiry == null) return false;
    final expiresAt =
        DateTime.fromMillisecondsSinceEpoch(expiry * 1000, isUtc: true);
    return DateTime.now().toUtc().isAfter(
        expiresAt.subtract(const Duration(seconds: 60)));
  }

  /// Ensures the session token is fresh, refreshing proactively if needed.
  static Future<void> _ensureFreshToken() async {
    if (_tokenNeedsRefresh()) {
      try {
        await _client.auth.refreshSession();
      } on AuthException catch (_) {
        await _client.auth.signOut();
        throw Exception('Your session has expired. Please sign in again.');
      } catch (_) {
        // Best-effort refresh — if it fails for a non-auth reason, proceed
        // and let the 401 handler below catch any resulting auth error.
      }
    }
  }

  /// Invokes an edge function. Proactively refreshes if token is near expiry,
  /// and on 401 refreshes once and retries.
  static Future<Map<String, dynamic>> _invoke(
      String fn, Map<String, dynamic> body) async {
    if (_client.auth.currentSession == null) {
      throw Exception('You must be signed in to use this feature.');
    }

    // Proactively refresh if the token is expiring soon (key fix for Android).
    await _ensureFreshToken();

    try {
      return await _call(fn, body);
    } on FunctionException catch (e) {
      if (e.status != 401) {
        throw Exception(_extractMessage(e));
      }
      // 401 — try refreshing the token once and retry.
      try {
        await _client.auth.refreshSession();
      } on AuthException catch (_) {
        await _client.auth.signOut();
        throw Exception('Your session has expired. Please sign in again.');
      } catch (_) {
        throw Exception('Your session has expired. Please sign in again.');
      }
      try {
        return await _call(fn, body);
      } on FunctionException catch (retryErr) {
        throw Exception(_extractMessage(retryErr));
      }
    } on Exception catch (e) {
      // Edge functions may return {"error": "Unauthorized"} as a 401 body.
      // _call converts that to Exception('Unauthorized'). Treat it as a 401.
      final msg = e.toString();
      if (msg.contains('Unauthorized') || msg.contains('Invalid JWT') ||
          msg.contains('invalid JWT') || msg.contains('JWT expired')) {
        try {
          await _client.auth.refreshSession();
        } on AuthException catch (_) {
          await _client.auth.signOut();
          throw Exception('Your session has expired. Please sign in again.');
        } catch (_) {
          throw Exception('Your session has expired. Please sign in again.');
        }
        return await _call(fn, body);
      }
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> _call(
      String fn, Map<String, dynamic> body) async {
    final session = _client.auth.currentSession;
    final headers = session != null
        ? {'Authorization': 'Bearer ${session.accessToken}'}
        : <String, String>{};
    final response =
        await _client.functions.invoke(fn, body: body, headers: headers);
    final data = response.data;
    if (data is Map<String, dynamic>) {
      if (data.containsKey('error') && data['error'] != null) {
        throw Exception(data['error'].toString());
      }
      return data;
    }
    return {'result': data};
  }

  static String _extractMessage(FunctionException e) {
    final details = e.details;
    if (details is Map) {
      return (details['message'] ?? details['error'])?.toString() ??
          'Function error (${e.status})';
    }
    return details?.toString() ?? 'Function error (${e.status})';
  }

  // generate-brief
  static Future<Map<String, dynamic>> generateBrief(String query) =>
      _invoke('generate-brief', {'query': query});

  // find-freelancers
  static Future<Map<String, dynamic>> findFreelancers({
    required String searchId,
    required Map<String, dynamic> brief,
    List<String> platforms = const ['fiverr', 'freelancer', 'contra'],
  }) {
    final budget = brief['budget'] as Map? ?? {};
    final skills = List<String>.from(brief['skills'] ?? []);
    return _invoke('find-freelancers', {
      'searchId': searchId,
      'skills': skills,
      'budget_min': (brief['budget_min'] ?? budget['min'] ?? 0).toInt(),
      'budget_max': (brief['budget_max'] ?? budget['max'] ?? 9999).toInt(),
      'platforms': platforms,
      'summary': brief['summary'] ?? brief['description'] ?? '',
    });
  }

  // generate-outreach
  static Future<Map<String, dynamic>> generateOutreach({
    required String freelancerId,
    required String searchId,
    required Map<String, dynamic> brief,
  }) =>
      _invoke('generate-outreach', {
        'freelancer_id': freelancerId,
        'search_id': searchId,
        'brief': brief,
      });

  // generate-interview
  static Future<Map<String, dynamic>> generateInterview({
    required String freelancerId,
    required Map<String, dynamic> brief,
  }) =>
      _invoke('generate-interview', {
        'freelancer_id': freelancerId,
        'brief': brief,
      });

  // generate-negotiation
  static Future<Map<String, dynamic>> generateNegotiation({
    required String freelancerId,
    required Map<String, dynamic> brief,
  }) =>
      _invoke('generate-negotiation', {
        'freelancer_id': freelancerId,
        'brief': brief,
      });

  // generate-contract
  static Future<Map<String, dynamic>> generateContract({
    required String freelancerId,
    required Map<String, dynamic> brief,
    double? totalAmount,
  }) =>
      _invoke('generate-contract', {
        'freelancer_id': freelancerId,
        'brief': brief,
        if (totalAmount != null) 'total_amount': totalAmount,
      });

  // refresh-profile
  static Future<Map<String, dynamic>> refreshProfile(String freelancerId) =>
      _invoke('refresh-profile', {'freelancer_id': freelancerId});
}
