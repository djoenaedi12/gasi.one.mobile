final class AccountKey {
  const AccountKey(this.companyCode, this.username);
  final String companyCode;
  final String username;
  String get installedPrefix => '$companyCode;$username';
  @override
  bool operator ==(Object other) =>
      other is AccountKey &&
      other.companyCode == companyCode &&
      other.username == username;
  @override
  int get hashCode => Object.hash(companyCode, username);
}
