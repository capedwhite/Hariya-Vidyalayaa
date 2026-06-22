import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'user_profile_provider.dart';

/// Subscribes to real-time changes on the current user's user_profiles row.
/// When the server pushes an UPDATE (e.g. total_xp changed after a quiz),
/// we invalidate currentUserProfileProvider so every widget that watches it
/// re-fetches and shows the updated XP instantly.
final realtimeXpProvider = StreamProvider.autoDispose<void>((ref) async* {
  final profile = await ref.read(currentUserProfileProvider.future);
  final userId  = profile?['id'] as String?;
  if (userId == null) return;

  final stream = Supabase.instance.client
      .from('user_profiles')
      .stream(primaryKey: ['id'])
      .eq('id', userId);

  await for (final _ in stream) {
    ref.invalidate(currentUserProfileProvider);
    yield null;
  }
});
