import 'package:shared_preferences/shared_preferences.dart';

// Yeh class data ko permanent save/load karegi
class StorageProvider {
  // Pehle, humein preferences ko load karna hai
  static late SharedPreferences _preferences;

  // Yeh function 'main.dart' se call hoga (Sirf ek baar)
  static Future<void> initialize() async {
    _preferences = await SharedPreferences.getInstance();
  }

  // --- Naye Static Functions (Data Save/Load karne ke liye) ---

  // String (Business Details)
  static Future<void> saveString(String key, String value) async {
    await _preferences.setString(key, value);
  }

  static String loadString(String key) {
    return _preferences.getString(key) ??
        ''; // Agar kuch na milay to khali string
  }

  // List<String> (Clients, Products, Terms, Quotations)
  static Future<void> saveStringList(String key, List<String> value) async {
    await _preferences.setStringList(key, value);
  }

  static List<String> loadStringList(String key) {
    return _preferences.getStringList(key) ??
        []; // Agar kuch na milay to khali list
  }
}
