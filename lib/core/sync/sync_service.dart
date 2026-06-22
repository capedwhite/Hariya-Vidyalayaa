import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../connectivity_service.dart';
import '../isar_client.dart';
import '../supabase_client.dart';
import '../../shared/isar_collections/isar_badge.dart';
import '../../shared/isar_collections/isar_pending_action.dart';

/// Watched once on startup via app.dart. Creates the service and kicks off
/// an initial flush of any queued offline writes.
final syncServiceProvider = Provider<SyncService>((ref) {
  final service = SyncService._();
  // Flush after the first frame so Isar and Supabase are fully ready
  Future.microtask(service.flush);
  return service;
});

class SyncService {
  SyncService._();

  bool _isFlushing = false;

  Future<void> flush() async {
    if (_isFlushing) return;
    _isFlushing = true;

    try {
      if (!await ConnectivityService.isOnline()) return;
      if (SupabaseClientService.instance.currentUserId == null) return;

      await _flushPendingActions();
      await _flushBadges();
    } finally {
      _isFlushing = false;
    }
  }

  Future<void> _flushPendingActions() async {
    final isar = IsarClient.instance;
    final pending = (await isar.isarPendingActions
            .filter()
            .isarIdGreaterThan(-1)
            .findAll())
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    if (pending.isEmpty) return;

    final client     = Supabase.instance.client;
    final succeeded  = <int>[];

    for (final action in pending) {
      try {
        final payload = jsonDecode(action.payload) as Map<String, dynamic>;
        await _execute(client, action.tableName, action.action, payload);
        succeeded.add(action.isarId);
      } catch (_) {
        // Leave failed actions in queue for next attempt
      }
    }

    if (succeeded.isNotEmpty) {
      await isar.writeTxn(() => isar.isarPendingActions.deleteAll(succeeded));
    }
  }

  /// Syncs any badges that were awarded offline.
  Future<void> _flushBadges() async {
    final isar   = IsarClient.instance;
    final client = Supabase.instance.client;

    final unsynced = await isar.isarBadges
        .filter()
        .isSyncedEqualTo(false)
        .findAll();

    for (final badge in unsynced) {
      if (badge.badgeCode.isEmpty || badge.userId.isEmpty) continue;
      try {
        // Look up badge UUID by code and insert into user_badges
        final row = await client
            .from('badges')
            .select('id')
            .eq('code', badge.badgeCode)
            .maybeSingle();
        if (row == null) continue;

        await client.from('user_badges').upsert({
          'user_id':  badge.userId,
          'badge_id': row['id'],
        }, onConflict: 'user_id,badge_id');

        await isar.writeTxn(() async {
          badge.isSynced = true;
          await isar.isarBadges.put(badge);
        });
      } catch (_) {
        // Retry on next flush
      }
    }
  }

  Future<void> _execute(
    SupabaseClient client,
    String table,
    String action,
    Map<String, dynamic> payload,
  ) async {
    switch (action) {
      case 'upsert':
        await client.from(table).upsert(payload);
      case 'insert':
        await client.from(table).insert(payload);
      case 'update':
        final id = payload['id'];
        if (id == null) return;
        final data = Map<String, dynamic>.from(payload)..remove('id');
        await client.from(table).update(data).eq('id', id as String);
      case 'delete':
        final id = payload['id'];
        if (id == null) return;
        await client.from(table).delete().eq('id', id as String);
    }
  }
}
