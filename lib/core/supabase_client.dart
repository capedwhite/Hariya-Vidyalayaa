import 'package:supabase_flutter/supabase_flutter.dart';

// call this anywhere in the app to get the supabase client
// example: SupabaseClient.db.from('students').select()
class SupabaseDb {
  static SupabaseClient get db => Supabase.instance.client;
}