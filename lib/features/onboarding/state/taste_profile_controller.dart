import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_preferences.dart';

/// Holds the diner profile for the life of the app and mirrors it to disk so a
/// returning user skips onboarding.
class TasteProfileController extends ChangeNotifier {
  TasteProfileController(this._storage);

  static const _storageKey = 'dishly.taste_profile';

  final SharedPreferences _storage;

  UserPreferences _preferences = const UserPreferences();
  bool _isSaved = false;

  UserPreferences get preferences => _preferences;
  bool get hasSavedProfile => _isSaved;

  void restore() {
    final saved = UserPreferences.tryDecode(_storage.getString(_storageKey));
    if (saved == null || !saved.isComplete) return;
    _preferences = saved;
    _isSaved = true;
    notifyListeners();
  }

  void update(UserPreferences preferences) {
    _preferences = preferences;
    notifyListeners();
  }

  void startFresh() {
    _preferences = const UserPreferences();
    notifyListeners();
  }

  Future<void> commit() async {
    _isSaved = true;
    notifyListeners();
    await _storage.setString(_storageKey, _preferences.encode());
  }
}
