import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:hive_flutter/hive_flutter.dart';

class AccountDatabase {
  static Database? _database;
  static bool _sqliteUnavailable = false;
  static const _fallbackBox = 'accounts_fallback';

  static Future<Database> get database async {
    if (_database != null) return _database!;
    final path = join(await getDatabasesPath(), 'price_compare.db');
    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE accounts (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            email TEXT NOT NULL UNIQUE,
            phone TEXT NOT NULL,
            password_hash TEXT NOT NULL
          )
        ''');
      },
    );
    return _database!;
  }

  static Future<void> createAccount({
    required String name,
    required String email,
    required String phone,
    required String passwordHash,
  }) async {
    try {
      final db = await database;
      await db.insert(
        'accounts',
        {'name': name, 'email': email, 'phone': phone, 'password_hash': passwordHash},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (_) {
      _sqliteUnavailable = true;
      await Hive.openBox(_fallbackBox);
      await Hive.box(_fallbackBox).put(email, {
        'name': name,
        'email': email,
        'phone': phone,
        'password_hash': passwordHash,
      });
    }
  }

  static Future<Map<String, Object?>?> findAccount(String email) async {
    if (_sqliteUnavailable) return _fallbackAccount(email);
    try {
      final db = await database;
      final rows = await db.query('accounts', where: 'email = ?', whereArgs: [email], limit: 1);
      return rows.isEmpty ? null : rows.first;
    } catch (_) {
      _sqliteUnavailable = true;
      return _fallbackAccount(email);
    }
  }

  static Future<Map<String, Object?>?> _fallbackAccount(String email) async {
    await Hive.openBox(_fallbackBox);
    final value = Hive.box(_fallbackBox).get(email);
    if (value is Map) return value.map((key, item) => MapEntry(key.toString(), item));
    return null;
  }

  static Future<Map<String, Object?>?> findLoggedAccount() async {
    final db = await database;
    final rows = await db.query('accounts', limit: 1);
    return rows.isEmpty ? null : rows.first;
  }

  static Future<void> updateAccount({
    required String email,
    required String name,
    required String phone,
  }) async {
    if (_sqliteUnavailable) {
      await Hive.openBox(_fallbackBox);
      final value = Hive.box(_fallbackBox).get(email);
      if (value is Map) {
        await Hive.box(_fallbackBox).put(email, {
          ...value.map((key, item) => MapEntry(key.toString(), item)),
          'name': name,
          'phone': phone,
        });
      }
      return;
    }
    try {
      final db = await database;
      await db.update('accounts', {'name': name, 'phone': phone}, where: 'email = ?', whereArgs: [email]);
    } catch (_) {
      _sqliteUnavailable = true;
      await updateAccount(email: email, name: name, phone: phone);
    }
  }

  static Future<void> deleteAccount(String email) async {
    if (_sqliteUnavailable) {
      await Hive.openBox(_fallbackBox);
      await Hive.box(_fallbackBox).delete(email);
      return;
    }
    try {
      final db = await database;
      await db.delete('accounts', where: 'email = ?', whereArgs: [email]);
    } catch (_) {
      _sqliteUnavailable = true;
      await deleteAccount(email);
    }
  }

  static Future<bool> changeEmail({
    required String currentEmail,
    required String newEmail,
  }) async {
    if (_sqliteUnavailable) {
      await Hive.openBox(_fallbackBox);
      final value = Hive.box(_fallbackBox).get(currentEmail);
      if (value is! Map) return false;
      final account = value.map((key, item) => MapEntry(key.toString(), item));
      account['email'] = newEmail;
      await Hive.box(_fallbackBox).delete(currentEmail);
      await Hive.box(_fallbackBox).put(newEmail, account);
      return true;
    }
    try {
      final db = await database;
      final count = await db.update(
        'accounts',
        {'email': newEmail},
        where: 'email = ?',
        whereArgs: [currentEmail],
      );
      return count > 0;
    } catch (_) {
      _sqliteUnavailable = true;
      return changeEmail(currentEmail: currentEmail, newEmail: newEmail);
    }
  }

  static Future<void> changePassword({
    required String email,
    required String passwordHash,
  }) async {
    if (_sqliteUnavailable) {
      await Hive.openBox(_fallbackBox);
      final value = Hive.box(_fallbackBox).get(email);
      if (value is Map) {
        await Hive.box(_fallbackBox).put(email, {
          ...value.map((key, item) => MapEntry(key.toString(), item)),
          'password_hash': passwordHash,
        });
      }
      return;
    }
    try {
      final db = await database;
      await db.update(
        'accounts',
        {'password_hash': passwordHash},
        where: 'email = ?',
        whereArgs: [email],
      );
    } catch (_) {
      _sqliteUnavailable = true;
      await changePassword(email: email, passwordHash: passwordHash);
    }
  }
}
