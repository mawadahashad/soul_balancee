// lib/data/user_repository.dart
import 'sqflitedb.dart';

class UserRepository {
  final SqlDb _sqlDb = SqlDb();

  Future<bool> registerUser(
      String username, String email, String password) async {
    final sql = '''
      INSERT INTO "users" ("username", "email", "password")
      VALUES ('$username', '$email', '$password')
    ''';

    try {
      await _sqlDb.insertData(sql);
      return true;
    } catch (_) {
      return false; // غالباً إيميل مكرر
    }
  }

  /// 0 = email not found
  /// 1 = success
  /// 2 = wrong password
  Future<int> loginWithStatus(String email, String password) async {
    final sqlEmail = '''
      SELECT * FROM "users"
      WHERE email = '$email'
      LIMIT 1
    ''';

    final rowsEmail = await _sqlDb.selectData(sqlEmail);
    if (rowsEmail.isEmpty) {
      return 0;
    }

    final sql = '''
      SELECT * FROM "users"
      WHERE email = '$email' AND password = '$password'
      LIMIT 1
    ''';

    final rows = await _sqlDb.selectData(sql);
    if (rows.isNotEmpty) {
      return 1;
    } else {
      return 2;
    }
  }
}
