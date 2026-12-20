import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:epeoplecare/provider/preferences_provider.dart';
import 'package:epeoplecare/model/appearance_setting.dart';
import 'package:epeoplecare/model/base_model.dart';

class AppearanceSettingProvider {
  Future<SecurePreferences> prefInstanc = PreferencesProvider.instance;

  Future<String> getWelcomePage() async {
    final SecurePreferences pref = await prefInstanc;
    return pref.getString("welcome_page_mobile") ?? "";
  }

  Future<String> getAppName() async {
    final SecurePreferences pref = await prefInstanc;
    return pref.getString("app_name") ?? "";
  }

  Future<String> getAppLogo() async {
    final SecurePreferences pref = await prefInstanc;
    return pref.getString("app_logo") ?? "";
  }

  Future<String> getColor() async {
    final SecurePreferences pref = await prefInstanc;
    return pref.getString("color_mobile") ?? "";
  }

  Future<String> getAccentColor() async {
    final SecurePreferences pref = await prefInstanc;
    return pref.getString("accent_color_mobile") ?? "";
  }

  Future<bool> setAppearanceSetting(AppearanceSetting? appearanceSetting) async {
    if(appearanceSetting != null) {
      final SecurePreferences pref = await prefInstanc;
      for (final MapEntry(:key, :value) in appearanceSetting.toJson().entries) {
        if(key == "id" || key == "version" || key == "sidebar_elevation") {
          await pref.setInt(key, value ?? 0);
        } else if(key == "navbar_border" || key == "dark_mode") {
          await pref.setBool(key, value ?? false);
        } else if(key == "custom_values" || key == "medias") {
          
        } else {
          await pref.setString(key, value ?? "");
        }
        
      }
    }

    return true;
  }

  Future<AppearanceSetting?> getAppearanceSetting() async {
    final SecurePreferences pref = await prefInstanc;

    if(!pref.containsKey("app_name")) return null;

    return AppearanceSetting(
      pref.getInt("id"),
      pref.getString("creator"),
      pref.getString("creation_time"),
      pref.getString("updater"),
      pref.getString("update_time"),
      pref.getInt("version"),
      BaseModel.getCustomValue(null),
      BaseModel.getMedia(null),
      pref.getString("app_name") ?? "",
      pref.getString("app_logo") ?? "",
      pref.getString("sidebar_theme") ?? "",
      pref.getString("sidebar_variant") ?? "",
      pref.getInt("sidebar_elevation") ?? 0,
      pref.getString("navbar_theme") ?? "",
      pref.getString("navbar_variant") ?? "",
      pref.getBool("navbar_border") ?? false,
      pref.getBool("dark_mode") ?? false,
      pref.getString("custom_style") ?? "",
      pref.getString("welcome_page_web") ?? "",
      pref.getString("welcome_page_mobile") ?? "",
      pref.getString("color_mobile") ?? "",
      pref.getString("accent_color_mobile") ?? "",
    );
  }

  Future<bool> destroyAppearanceSetting() async {
    final SecurePreferences pref = await prefInstanc;
    await pref.remove("id");
    await pref.remove("creator");
    await pref.remove("creation_time");
    await pref.remove("updater");
    await pref.remove("update_time");
    await pref.remove("version");
    await pref.remove("app_name");
    await pref.remove("app_logo");
    await pref.remove("sidebar_theme");
    await pref.remove("sidebar_variant");
    await pref.remove("sidebar_elevation");
    await pref.remove("navbar_theme");
    await pref.remove("navbar_variant");
    await pref.remove("navbar_border");
    await pref.remove("dark_mode");
    await pref.remove("custom_style");
    await pref.remove("welcome_page_web");
    await pref.remove("welcome_page_mobile");
    await pref.remove("color_mobile");
    await pref.remove("accent_color_mobile");
    return true;
  }
}