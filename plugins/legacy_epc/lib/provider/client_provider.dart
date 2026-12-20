import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:epeoplecare/provider/preferences_provider.dart';
import 'package:epeoplecare/model/base_model.dart';
import 'package:epeoplecare/model/client.dart';
import 'package:epeoplecare/provider/encoder_provider.dart';

class ClientProvider {
  Future<SecurePreferences> prefInstance = PreferencesProvider.instance;

  Future<String> getUrl() async {
    final SecurePreferences pref = await prefInstance;
    return pref.getString("url") ?? "";
  }

  Future<String> getClientId() async {
    final SecurePreferences pref = await prefInstance;
    return pref.getString("client_id") ?? "";
  }

  Future<String> getClientSecret() async {
    final SecurePreferences pref = await prefInstance;
    return pref.getString("client_secret") ?? "";
  }

  Future<bool> isClient() async {
    final SecurePreferences pref = await prefInstance;
    String isLogin = pref.getString("isClient") ?? "";
    return isLogin == "1" ? true : false;
  }

  Future<bool> setClient(Client? client, String prefix) async {
    if(client != null) {
      final SecurePreferences pref = await prefInstance;
      for (final MapEntry(:key, :value) in client.toJson().entries) {
        if(key == "id" || key == "version") {
          await pref.setInt(prefix + key, value ?? 0);
        } else if(key == "custom_values" || key == "medias") {
          
        } else {
          await pref.setString(prefix + key, value ?? "");
        }
        
      }
      await pref.setString("${prefix}isClient", "1");
    }

    return true;
  }

  Future<Client?> getClient(String prefix) async {
    final SecurePreferences pref = await prefInstance;

    if(!pref.containsKey("${prefix}code")) return null;
    
    return Client(
      pref.getInt("${prefix}id") ?? 0,
      pref.getString("${prefix}creator") ?? "",
      pref.getString("${prefix}creation_time") ?? "",
      pref.getString("${prefix}updater") ?? "",
      pref.getString("${prefix}update_time") ?? "",
      pref.getInt("${prefix}version") ?? 0,
      BaseModel.getCustomValue(null),
      BaseModel.getMedia(null),
      pref.getString("${prefix}code") ?? "",
      pref.getString("${prefix}name") ?? "",
      pref.getString("${prefix}url") ?? "",
      pref.getString("${prefix}image") ?? "",
      pref.getString("${prefix}client_id") ?? "",
      pref.getString("${prefix}client_secret") ?? "",
    );
  }

  Future<bool> destroyClient() async {
    final SecurePreferences pref = await prefInstance;
    await pref.remove("id");
    await pref.remove("creator");
    await pref.remove("creation_time");
    await pref.remove("updater");
    await pref.remove("update_time");
    await pref.remove("version");
    await pref.remove("code");
    await pref.remove("name");
    await pref.remove("url");
    await pref.remove("image");
    await pref.remove("client_id");
    await pref.remove("client_secret");
    await pref.remove("isClient");
    return true;
  }

  String safeBase64Decode(String value) {
    try {
      return EncoderProvider().decode(value.split("").reversed.join());
    } catch (_) {
      return value;
    }
  }
}