import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/app_user.dart';

class StorageService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const String _userKey = 'app_user';

  Future<void> saveUser(AppUser user) async {
    try {
      await _storage.write(key: _userKey, value: user.toJsonString());
    } catch (e) {
      // Handle storage errors
    }
  }

  Future<AppUser?> getUser() async {
    try {
      final userJson = await _storage.read(key: _userKey);
      if (userJson != null) {
        return AppUser.fromJsonString(userJson);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> deleteUser() async {
    try {
      await _storage.delete(key: _userKey);
    } catch (e) {
      // Handle storage errors
    }
  }
}
