import 'package:isar/isar.dart';

part 'isar_content_completion.g.dart';

@collection
class IsarContentCompletion {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true)
  String id = '';

  @Index()
  String userId = '';

  String contentId = '';

  // 'video' | 'quiz' | 'eco_challenge'
  String contentType = '';

  DateTime completedAt = DateTime.now();
  bool isSynced = false;
}
