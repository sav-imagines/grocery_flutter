import 'package:shared_preferences/shared_preferences.dart';

class PreferencesManager {
  static SharedPreferencesWithCache? prefs = null;

  static Future<Preferences> getPreferences() async {
    prefs ??= await SharedPreferencesWithCache.create(
      cacheOptions:
          const SharedPreferencesWithCacheOptions(), // no allowlist, cache all
    );
    var setUrl = prefs!.getString('url');
    if (setUrl == null) {
      setUrl = Preferences.defaultPrefs.apiURL;
      prefs!.setString('url', setUrl);
    }
    return Preferences(setUrl);
  }
}

class Preferences {
  static final Preferences defaultPrefs = Preferences(
    "https://grocery.savimagines.nl",
  );
  final String apiURL;

  Preferences(this.apiURL);
}
