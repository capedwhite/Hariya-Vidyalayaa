import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

part 'isar_client.g.dart';

@Collection()
class PhoneContact {
  PhoneContact({this.id = Isar.autoIncrement, required this.name, required this.phoneNumber, DateTime? createdAt})
      : createdAt = createdAt ?? DateTime.now();

  Id id;

  String name;

  String phoneNumber;

  DateTime createdAt;
}

class IsarClient {
  static late Isar instance;

  static Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    instance = await Isar.open(
      [PhoneContactSchema],
      directory: dir.path,
    );
  }

  static IsarCollection<PhoneContact> get contacts => instance.collection<PhoneContact>();

  static Future<void> addContact(PhoneContact contact) async {
    await instance.writeTxn(() async {
      await contacts.put(contact);
    });
  }

  static Future<List<PhoneContact>> getAllContacts() async {
    return await contacts.where().sortByCreatedAt().findAll();
  }

  static Future<PhoneContact?> findContactByPhone(String phoneNumber) async {
    return await contacts.filter().phoneNumberEqualTo(phoneNumber).findFirst();
  }

  static Future<void> deleteContact(Id id) async {
    await instance.writeTxn(() async {
      await contacts.delete(id);
    });
  }
}
