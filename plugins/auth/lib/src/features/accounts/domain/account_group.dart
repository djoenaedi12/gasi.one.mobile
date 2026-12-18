import 'account_key.dart';

final class AccountGroup {
  const AccountGroup({
    required this.groupId,
    required this.members,
    this.activeAccount,
  });
  final String groupId;
  final List<AccountKey> members;
  final AccountKey? activeAccount;
}
