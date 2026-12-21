import 'package:hive_flutter/hive_flutter.dart';

class LocalStore {
  static const favorites = 'favorites';
  static const shopping = 'shopping';
  static const history = 'history';
  static const settings = 'settings';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox<String>(favorites),
      Hive.openBox<String>(shopping),
      Hive.openBox<String>(history),
      Hive.openBox(settings),
    ]);
  }
}
