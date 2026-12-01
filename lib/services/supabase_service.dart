import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static SupabaseClient get client => Supabase.instance.client;

  // ─── Auth ────────────────────────────────────────────────────────────────

  static User? get currentUser => client.auth.currentUser;

  static Stream<AuthState> get authStateChanges =>
      client.auth.onAuthStateChange;

  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? fullName,
  }) =>
      client.auth.signUp(
        email: email,
        password: password,
        data: fullName != null ? {'full_name': fullName} : null,
      );

  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) =>
      client.auth.signInWithPassword(email: email, password: password);

  static Future<void> signOut() => client.auth.signOut();

  static Future<void> resetPassword(String email) =>
      client.auth.resetPasswordForEmail(email);

  static Future<void> signInWithGoogle() {
    String? redirectTo;
    if (kIsWeb) {
      // For web/PWA: always redirect back to /auth so the auth state is picked up
      final origin = Uri.base.origin;
      redirectTo = '$origin/auth';
    } else {
      // For native Android/iOS: use the deep-link scheme
      redirectTo = 'io.supabase.freelancefinderai://login-callback';
    }
    return client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: redirectTo,
      authScreenLaunchMode: LaunchMode.platformDefault,
    );
  }

  // ─── Profile ─────────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>?> getProfile() async {
    final user = currentUser;
    if (user == null) return null;
    final res = await client
      .from('profiles')
      .select()
      .eq('user_id', user.id)
      .maybeSingle();
    return res;
  }

  static Future<void> updateProfile(Map<String, dynamic> data) async {
    final user = currentUser;
    if (user == null) return;
    await client.from('profiles').upsert({'user_id': user.id, ...data});
  }

  // ─── Searches ────────────────────────────────────────────────────────────

  static Future<List<Map<String, dynamic>>> getSearches() async {
    final user = currentUser;
    if (user == null) return [];
    final res = await client
        .from('searches')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  static Future<Map<String, dynamic>> createSearch(String query) async {
    final user = currentUser!;
    final res = await client
        .from('searches')
        .insert({'user_id': user.id, 'query': query, 'status': 'pending'})
        .select()
        .single();
    return res;
  }

  static Future<void> updateSearch(
      String searchId, Map<String, dynamic> data) async {
    await client.from('searches').update(data).eq('id', searchId);
  }

  // ─── Freelancers / Results ────────────────────────────────────────────────

  static Future<List<Map<String, dynamic>>> getSearchResults(
      String searchId) async {
    final res = await client
        .from('search_results')
        .select('*, freelancers(*)')
        .eq('search_id', searchId)
        .order('match_score', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  static Future<List<Map<String, dynamic>>> getSearchResultsByPlatform(
      String searchId, String platform, {int page = 0, int pageSize = 6}) async {
    final from = page * pageSize;
    final to = from + pageSize - 1;
    final res = await client
        .from('search_results')
        .select('*, freelancers(*)')
        .eq('search_id', searchId)
        .eq('freelancers.platform', platform)
        .order('match_score', ascending: false)
        .range(from, to);
    return List<Map<String, dynamic>>.from(res)
        .where((r) => (r['freelancers'] as Map?)?['platform'] == platform)
        .toList();
  }

  static Future<void> toggleBookmark(
      String searchResultId, bool value) async {
    await client
        .from('search_results')
        .update({'is_bookmarked': value}).eq('id', searchResultId);
  }

  static Future<List<Map<String, dynamic>>> getBookmarkedFreelancers() async {
    final user = currentUser;
    if (user == null) return [];
    // First get the user's search IDs
    final searches = await client
        .from('searches')
        .select('id')
        .eq('user_id', user.id);
    final searchIds = (searches as List)
        .map((s) => s['id']?.toString())
        .where((id) => id != null)
        .toList();
    if (searchIds.isEmpty) return [];
    final res = await client
        .from('search_results')
        .select('*, freelancers(*), searches(ai_brief)')
        .inFilter('search_id', searchIds)
        .eq('is_bookmarked', true)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  // ─── Outreach Messages ───────────────────────────────────────────────────

  static Future<List<Map<String, dynamic>>> getOutreachMessages(
      String searchId) async {
    final res = await client
        .from('outreach_messages')
        .select()
        .eq('search_id', searchId);
    return List<Map<String, dynamic>>.from(res);
  }

  // ─── Contracts ───────────────────────────────────────────────────────────

  static Future<List<Map<String, dynamic>>> getContracts() async {
    final user = currentUser;
    if (user == null) return [];
    final res = await client
        .from('contracts')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  // ─── Smart Alerts ────────────────────────────────────────────────────────

  static Future<List<Map<String, dynamic>>> getSmartAlerts() async {
    final user = currentUser;
    if (user == null) return [];
    final res = await client
        .from('smart_alerts')
        .select()
        .eq('user_id', user.id);
    return List<Map<String, dynamic>>.from(res);
  }
}
