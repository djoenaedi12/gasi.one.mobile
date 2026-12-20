
import 'package:gasione_core_starter/gasione_core_starter.dart';
import '../../domain/account_group.dart';
import '../../domain/account_key.dart';

final class AccountGroupStore {
  AccountGroupStore(this.preferences);
  final SecurePreferences preferences;
  AccountGroup? read() {
    final members = preferences.getStringList('auth.group.members');
    if (members == null || members.isEmpty) return null;
    AccountKey? decode(String? raw) {
      if (raw == null || !raw.contains(';')) return null;
      final index = raw.indexOf(';');
      return AccountKey(raw.substring(0, index), raw.substring(index + 1));
    }

    return AccountGroup(
      groupId: preferences.getString('auth.group.id') ?? '',
      members: [for (final member in members) ?decode(member)],
      activeAccount: decode(preferences.getString('auth.group.active')),
    );
  }

  Future<void> record(AccountKey key, {bool adding = false}) async {
    final members = adding
        ? [...?preferences.getStringList('auth.group.members')]
        : <String>[];
    if (!members.contains(key.installedPrefix)) {
      members.add(key.installedPrefix);
    }
    if (!adding || !preferences.containsKey('auth.group.id')) {
      await _check(
        preferences.setString(
          'auth.group.id',
          DateTime.now().microsecondsSinceEpoch.toString(),
        ),
      );
    }
    await _check(preferences.setStringList('auth.group.members', members));
    await _check(
      preferences.setString('auth.group.active', key.installedPrefix),
    );
  }

  Future<void> remove(AccountKey account) async {
    final remaining = [...?preferences.getStringList('auth.group.members')]
      ..remove(account.installedPrefix);
    if (remaining.isEmpty) {
      await clear();
      return;
    }
    await _check(preferences.setStringList('auth.group.members', remaining));
    if (preferences.getString('auth.group.active') == account.installedPrefix) {
      await _check(preferences.remove('auth.group.active'));
    }
  }

  Future<void> clear() async {
    for (final key in [
      'auth.group.members',
      'auth.group.id',
      'auth.group.active',
    ]) {
      await _check(preferences.remove(key));
    }
  }

  Future<void> _check(Future<bool> operation) async {
    if (!await operation) throw StateError('Could not update account group.');
  }
}
