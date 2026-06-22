import 'package:isar/isar.dart';

part 'isar_pending_action.g.dart';

@collection
class IsarPendingAction {
  Id isarId = Isar.autoIncrement;

  // Supabase table name to write to
  String tableName = '';

  // 'insert' | 'update' | 'delete'
  String action = '';

  // JSON-encoded row payload
  String payload = '';

  DateTime createdAt = DateTime.now();
}
