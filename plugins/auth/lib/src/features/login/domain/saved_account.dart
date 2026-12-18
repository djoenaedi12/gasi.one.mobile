import '../../accounts/domain/account_key.dart';

final class SavedAccount {
  const SavedAccount({
    required this.key,
    required this.displayName,
    this.companyName = '',
  });
  final AccountKey key;
  final String displayName;
  final String companyName;
  String get username => key.username;
}
