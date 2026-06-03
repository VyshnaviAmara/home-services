import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

class SessionService {
  SessionService(this._prefs);

  final SharedPreferences _prefs;

  Future<void> saveSession({required String userId, required String phone}) async {
    await _prefs.setString(AppConstants.sessionUserIdKey, userId);
    await _prefs.setString(AppConstants.sessionPhoneKey, phone);
  }

  Future<void> clearSession() async {
    await _prefs.remove(AppConstants.sessionUserIdKey);
    await _prefs.remove(AppConstants.sessionPhoneKey);
  }

  String? get userId => _prefs.getString(AppConstants.sessionUserIdKey);
  String? get phone => _prefs.getString(AppConstants.sessionPhoneKey);
  bool get hasSession => userId != null && userId!.isNotEmpty;
}
