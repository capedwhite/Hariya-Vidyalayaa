import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../shared/providers/user_profile_provider.dart';
import '../../../teacher/data/class_challenge_repository.dart';

// Active challenges created by teacher for the student's class
final studentChallengesProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final profile = await ref.watch(currentUserProfileProvider.future);
  final classId = profile?['class_id'] as String? ?? '';
  if (classId.isEmpty) return [];
  return ref
      .read(classChallengeRepositoryProvider)
      .fetchChallengesForStudent(classId);
});

// Challenge IDs the current student has already enrolled in
final myEnrolledChallengesProvider =
    FutureProvider.autoDispose<Set<String>>((ref) async {
  final profile   = await ref.watch(currentUserProfileProvider.future);
  final studentId = profile?['id'] as String? ?? '';
  if (studentId.isEmpty) return {};
  return ref
      .read(classChallengeRepositoryProvider)
      .myEnrolledChallengeIds(studentId);
});

// Student's own CO₂ breakdown (all time) used for the impact pie chart
class Co2Breakdown {
  final double transport;
  final double food;
  final double waste;
  const Co2Breakdown(
      {required this.transport, required this.food, required this.waste});
  double get total => transport + food + waste;
  static const empty = Co2Breakdown(transport: 0, food: 0, waste: 0);
}

final myImpactBreakdownProvider =
    FutureProvider.autoDispose<Co2Breakdown>((ref) async {
  final profile   = await ref.watch(currentUserProfileProvider.future);
  final userId    = profile?['id'] as String? ?? '';
  if (userId.isEmpty) return Co2Breakdown.empty;

  final rows = await Supabase.instance.client
      .from('daily_logs')
      .select('transport_co2_kg, food_co2_kg, waste_co2_kg')
      .eq('user_id', userId);

  double t = 0, f = 0, w = 0;
  for (final r in rows as List) {
    t += (r['transport_co2_kg'] as num?)?.toDouble() ?? 0;
    f += (r['food_co2_kg']      as num?)?.toDouble() ?? 0;
    w += (r['waste_co2_kg']     as num?)?.toDouble() ?? 0;
  }
  return Co2Breakdown(transport: t, food: f, waste: w);
});

// Notifier: enroll in a challenge
class EnrollChallengeNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> enroll(String challengeId) async {
    state = const AsyncLoading();
    try {
      final profile   = await ref.read(currentUserProfileProvider.future);
      final studentId = profile?['id'] as String? ?? '';
      await ref
          .read(classChallengeRepositoryProvider)
          .enroll(challengeId, studentId);
      ref.invalidate(myEnrolledChallengesProvider);
      state = const AsyncData(null);
    } catch (e, s) {
      state = AsyncError(e, s);
      rethrow;
    }
  }
}

final enrollChallengeProvider =
    AsyncNotifierProvider<EnrollChallengeNotifier, void>(
  EnrollChallengeNotifier.new,
);
