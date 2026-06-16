import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

// you'll import your isar model files here as you create them
// import '../shared/isar_models/isar_user_profile.dart';

class IsarClient {
  static late Isar instance;

  static Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    instance = await Isar.open(
      [
        // add your collection schemas here as you create them
        // IsarUserProfileSchema,
        // IsarDailyLogSchema,
      ],
      directory: dir.path,
    );
  }
}