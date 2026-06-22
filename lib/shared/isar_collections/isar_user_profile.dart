import 'package:isar/isar.dart';

part 'isar_user_profile.g.dart';

@collection
class IsarUserProfile {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true)
  String id = '';

  String schoolId = '';
  String classId = '';
  String username = '';

  // 'student' | 'teacher' | 'principal'
  String role = '';

  String pin = '';
  int xp = 0;
  int level = 1;
  int streak = 0;
  String climateIdentity = '';
  bool onboardingComplete = false;
  DateTime? lastSyncedAt;
}
