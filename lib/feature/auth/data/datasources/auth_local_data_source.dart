import 'dart:convert';

import 'package:hive_ce/hive_ce.dart';
import 'package:planmyweekend/core/error/exceptions.dart';
import 'package:planmyweekend/feature/auth/data/models/user_model.dart';
import 'package:uuid/uuid.dart';

abstract class AuthLocalDataSource {
  Future<UserModel> login(String email, String password);
  Future<UserModel> register(String name, String email, String password);
  Future<void> logout();
  Future<UserModel?> getCurrentUser();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  static const _sessionKey = 'session';
  static const _accountsKey = 'accounts';

  static const demoEmail = 'demo@planmyweekend.com';
  static const demoPassword = 'Demo@123';
  static const _demoUser = UserModel(
    uid: 'demo_user',
    name: 'Demo User',
    email: demoEmail,
  );

  final Box<String> _box;
  AuthLocalDataSourceImpl(this._box);

  Map<String, dynamic> _readAccounts() {
    final raw = _box.get(_accountsKey);
    return raw == null ? {} : jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> _saveSession(UserModel user) =>
      _box.put(_sessionKey, jsonEncode(user.toJson()));

  @override
  Future<UserModel?> getCurrentUser() async {
    final row = _box.get(_sessionKey);
    if (row == null) return null;
    return UserModel.fromJson(jsonDecode(row) as Map<String, dynamic>);
  }

  @override
  Future<UserModel> login(String email, String password) async {
    try {
      final key = email.trim().toLowerCase();

      if (key == demoEmail && password == demoPassword) {
        await _saveSession(_demoUser);
        return _demoUser;
      }

      final account = _readAccounts()[key] as Map<String, dynamic>?;
      if (account == null || account['password'] != password) {
        throw const AuthException('Invalid email or password');
      }

      final user = UserModel(
        uid: account['uid'] as String,
        name: account['name'] as String,
        email: key,
      );
      await _saveSession(user);
      return user;
    } on AuthException {
      rethrow;
    } catch (_) {
      throw const CacheException('Could not read local data');
    }
  }

  @override
  Future<void> logout() => _box.delete(_sessionKey);

  @override
  Future<UserModel> register(String name, String email, String password) async {
    try {
      final key = email.trim().toLowerCase();
      final accounts = _readAccounts();

      if (key == demoEmail || accounts.containsKey(key)) {
        throw const AuthException('An account with this email already exists');
      }

      final user = UserModel(
        uid: const Uuid().v4(),
        name: name.trim(),
        email: key,
      );
      accounts[key] = {
        'uid': user.uid,
        'name': user.name,
        'password': password,
      };
      await _box.put(_accountsKey, jsonEncode(accounts));
      await _saveSession(user);
      return user;
    } catch (_) {
      throw const CacheException('Could not save account.');
    }
  }
}
