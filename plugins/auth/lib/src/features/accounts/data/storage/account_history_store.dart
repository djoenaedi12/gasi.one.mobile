import 'dart:convert';

import 'package:gasione_core_starter/gasione_core_starter.dart';

import '../../../company/domain/entities/company_history_entry.dart';
import '../../../login/domain/saved_account.dart';
import '../../domain/account_key.dart';

/// Metadata only. The installed account index remains compatible with EPC.
final class AccountHistoryStore {
  AccountHistoryStore(this.preferences);
  final SecurePreferences preferences;
  static const _historyKey = 'auth.companyHistory.v1';

  List<SavedAccount> accounts(String company) => [
    for (final prefix
        in (preferences.getStringList('accounts') ?? const <String>[]).toSet())
      if (prefix.startsWith('$company;') && prefix.length > company.length + 1)
        SavedAccount(
          key: AccountKey(company, prefix.substring(company.length + 1)),
          displayName:
              preferences.getString('${prefix}display_name') ??
              prefix.substring(company.length + 1),
          companyName:
              preferences.getString('${company}name') ??
              (preferences.getString('code') == company
                  ? preferences.getString('name')
                  : null) ??
              company,
        ),
  ];

  List<CompanyHistoryEntry> history() {
    final records = <String, CompanyHistoryEntry>{};
    for (final raw
        in preferences.getStringList(_historyKey) ?? const <String>[]) {
      try {
        final row = jsonDecode(raw) as Map<String, dynamic>;
        final code = row['code'] as String;
        records[code] = CompanyHistoryEntry(
          code: code,
          name: row['name'] as String,
          lastUsedAt: DateTime.parse(row['lastUsedAt'] as String),
          accountCount: accounts(code).length,
        );
      } on Object {
        /* Ignore a corrupt history row, never credentials. */
      }
    }
    // Migrate history from installed company snapshots referenced by accounts.
    final codes = {
      for (final prefix
          in preferences.getStringList('accounts') ?? const <String>[])
        if (prefix.contains(';')) prefix.split(';').first,
      if (preferences.getString('code') case final String code
          when code.isNotEmpty)
        code,
    };
    for (final code in codes) {
      records.putIfAbsent(
        code,
        () => CompanyHistoryEntry(
          code: code,
          name:
              preferences.getString('${code}name') ??
              (preferences.getString('code') == code
                  ? preferences.getString('name')
                  : null) ??
              code,
          lastUsedAt: DateTime.fromMillisecondsSinceEpoch(0),
          accountCount: accounts(code).length,
        ),
      );
    }
    return records.values.toList()
      ..sort((a, b) => b.lastUsedAt.compareTo(a.lastUsedAt));
  }

  Future<void> rememberCompany(String code, String name) async {
    final rows = history().where((row) => row.code != code).toList();
    final values = [
      CompanyHistoryEntry(
        code: code,
        name: name,
        lastUsedAt: DateTime.now().toUtc(),
        accountCount: accounts(code).length,
      ),
      ...rows,
    ];
    if (!await preferences.setStringList(_historyKey, [
      for (final row in values)
        jsonEncode({
          'code': row.code,
          'name': row.name,
          'lastUsedAt': row.lastUsedAt.toIso8601String(),
        }),
    ])) {
      throw StateError('Could not save company history.');
    }
  }

  Future<void> remove(AccountKey key) async {
    final prefix = key.installedPrefix;
    final rows = [...?preferences.getStringList('accounts')]..remove(prefix);
    if (!await preferences.setStringList('accounts', rows)) {
      throw StateError('Could not remove account.');
    }
    for (final suffix in const [
      'access_token',
      'refresh_token',
      'token_type',
      'scope',
      'jti',
      'username',
      'device_token',
      'isLogin',
      'display_name',
    ]) {
      if (!await preferences.remove('$prefix$suffix')) {
        throw StateError('Could not remove account data.');
      }
    }
    await preferences.remove('auth.verification.$prefix');
    await preferences.remove('auth.skipped.$prefix');
  }
}
