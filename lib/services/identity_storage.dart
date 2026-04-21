import "package:shared_preferences/shared_preferences.dart";
import "package:uuid/uuid.dart";

class IdentityStorage {
  IdentityStorage(this._prefs);

  final SharedPreferences _prefs;
  static const _hostKey = "kahoot_mvp_host_client_id";
  static const _playerKey = "kahoot_mvp_player_id";

  static Future<IdentityStorage> instance() async {
    final prefs = await SharedPreferences.getInstance();
    return IdentityStorage(prefs);
  }

  String getOrCreateHostClientId() {
    var v = _prefs.getString(_hostKey);
    if (v == null || v.isEmpty) {
      v = const Uuid().v4();
      _prefs.setString(_hostKey, v);
    }
    return v;
  }

  String getOrCreatePlayerId() {
    var v = _prefs.getString(_playerKey);
    if (v == null || v.isEmpty) {
      v = const Uuid().v4();
      _prefs.setString(_playerKey, v);
    }
    return v;
  }
}
