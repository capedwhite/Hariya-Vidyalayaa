import 'package:isar/isar.dart';

part 'isar_badge.g.dart';

@collection
class IsarBadge {
  Id isarId = Isar.autoIncrement;

  // Composite: '{userId}_{badgeCode}'
  @Index(unique: true)
  String id = '';

  @Index()
  String userId = '';

  String badgeId = '';    // UUID from Supabase badges table
  String badgeCode = '';  // e.g. 'first_log', 'streak_3'
  String badgeName = '';
  String badgeIcon = '';
  DateTime earnedAt = DateTime.now();
  bool isSynced = false;
}
