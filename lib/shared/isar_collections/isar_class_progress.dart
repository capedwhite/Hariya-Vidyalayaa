import 'package:isar/isar.dart';

part 'isar_class_progress.g.dart';

@collection
class IsarClassProgress {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true)
  String id = '';

  @Index()
  String classId = '';

  // ISO date string: '2025-06-18'
  @Index()
  String date = '';

  int participationCount = 0;
  int totalStudents = 0;
  double avgCo2Kg = 0;
  DateTime? lastSyncedAt;
}
