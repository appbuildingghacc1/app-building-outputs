import 'package:shared_preferences/shared_preferences.dart';

abstract class KeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

class SharedPrefsStore implements KeyValueStore {
  SharedPreferences? _preferences;

  Future<SharedPreferences> _instance() async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  @override
  Future<String?> read(String key) async {
    final SharedPreferences preferences = await _instance();
    return preferences.getString(key);
  }

  @override
  Future<void> write(String key, String value) async {
    final SharedPreferences preferences = await _instance();
    await preferences.setString(key, value);
  }

  @override
  Future<void> remove(String key) async {
    final SharedPreferences preferences = await _instance();
    await preferences.remove(key);
  }
}

class MemoryKeyValueStore implements KeyValueStore {
  final Map<String, String> _values = <String, String>{};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _values.remove(key);
  }
}
