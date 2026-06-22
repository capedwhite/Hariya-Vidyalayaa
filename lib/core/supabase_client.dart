import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';

class SupabaseClientService {
  static final SupabaseClientService _instance = SupabaseClientService._internal();
  late final SupabaseClient _client;

  SupabaseClientService._internal();

  static SupabaseClientService get instance => _instance;
  SupabaseClient get client => _client;

  static Future<void> initialize({
    required String supabaseUrl,
    required String supabaseAnonKey,
  }) async {
    await Supabase.initialize(
      url: supabaseUrl,
      publishableKey: supabaseAnonKey,
      debug: kDebugMode,
    );
    _instance._client = Supabase.instance.client;
  }

  bool get isAuthenticated => client.auth.currentSession != null;
  User? get currentUser => client.auth.currentUser;
  String? get currentUserId => client.auth.currentUser?.id;
  Stream<AuthState> get authStateStream => client.auth.onAuthStateChange;

  Future<void> dispose() async {
    await client.removeAllChannels();
  }
}
