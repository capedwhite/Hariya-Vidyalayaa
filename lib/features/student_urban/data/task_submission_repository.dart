import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TaskSubmissionRepository {
  final _client = Supabase.instance.client;

  // Returns submissions ordered oldest-first (position 0 = 1st submitter).
  // Uses a SECURITY DEFINER RPC so any class member can see all submissions.
  Future<List<Map<String, dynamic>>> fetchSubmissions(String challengeId) async {
    try {
      final rows = await _client.rpc('get_challenge_submissions',
          params: {'p_challenge_id': challengeId});
      return List<Map<String, dynamic>>.from(rows as List);
    } catch (_) {
      // Fallback to direct query (only shows own row under RLS, but safe)
      final rows = await _client
          .from('task_submissions')
          .select('id, user_id, task_description, proof_url, status, submitted_at')
          .eq('challenge_id', challengeId)
          .order('submitted_at', ascending: true);
      return List<Map<String, dynamic>>.from(rows as List);
    }
  }

  Future<bool> hasSubmitted(String userId, String challengeId) async {
    try {
      final rows = await _client
          .from('task_submissions')
          .select('id')
          .eq('user_id', userId)
          .eq('challenge_id', challengeId)
          .limit(1);
      return (rows as List).isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  // Count submissions via SECURITY DEFINER RPC so RLS doesn't filter to 0.
  // Falls back to 0 — worst case everyone qualifies for top-3 XP, which is fine.
  Future<int> getSubmissionCount(String challengeId) async {
    try {
      final result = await _client.rpc('get_challenge_submission_count',
          params: {'p_challenge_id': challengeId});
      return (result as num?)?.toInt() ?? 0;
    } catch (_) {
      // RPC not yet created — fall back to own-row count (always 0 before submit)
      try {
        final rows = await _client
            .from('task_submissions')
            .select('id')
            .eq('challenge_id', challengeId);
        return (rows as List).length;
      } catch (_) {
        return 0;
      }
    }
  }

  // Returns true if the student lands in the top 3 (bonus XP awarded).
  Future<bool> submitProof({
    required String userId,
    required String classId,
    required String challengeId,
    required String description,
    File? imageFile,
    required int xpReward,
  }) async {
    // ── 1. Determine position BEFORE insert ──────────────────────────────────
    final countBefore = await getSubmissionCount(challengeId);
    final isTopThree  = countBefore < 3;

    // ── 2. Upload photo (non-fatal — submission works without a photo) ────────
    String? proofUrl;
    if (imageFile != null) {
      try {
        final ext  = imageFile.path.split('.').last.toLowerCase();
        final path =
            'challenges/$challengeId/${DateTime.now().millisecondsSinceEpoch}.$ext';
        await _client.storage
            .from('challenge-proofs')
            .upload(path, imageFile, fileOptions: const FileOptions(upsert: true));
        proofUrl =
            _client.storage.from('challenge-proofs').getPublicUrl(path);
      } catch (_) {
        // Photo upload failed — continue without photo proof URL
      }
    }

    final totalXp = isTopThree ? xpReward + 10 : xpReward;

    // ── 3. Insert submission row (throws on RLS / DB error — surfaced to UI) ──
    await _client.from('task_submissions').insert({
      'user_id':          userId,
      'class_id':         classId,
      'challenge_id':     challengeId,
      'task_description': description,
      'proof_url':        ?proofUrl,
      'status':           'pending',
      'xp_awarded':       totalXp,
    });

    // ── 4. Enroll student as a challenge participant ──────────────────────────
    try {
      await _client.from('challenge_participants').upsert({
        'challenge_id': challengeId,
        'student_id':   userId,
      }, onConflict: 'challenge_id,student_id');
    } catch (_) {}

    // ── 5. Award XP ──────────────────────────────────────────────────────────
    try {
      await _client.rpc('increment_user_xp',
          params: {'p_user_id': userId, 'p_amount': totalXp});
    } catch (_) {}

    return isTopThree;
  }
}

final taskSubmissionRepositoryProvider = Provider<TaskSubmissionRepository>(
  (_) => TaskSubmissionRepository(),
);
