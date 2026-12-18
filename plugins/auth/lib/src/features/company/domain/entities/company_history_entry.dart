final class CompanyHistoryEntry {
  const CompanyHistoryEntry({
    required this.code,
    required this.name,
    required this.lastUsedAt,
    required this.accountCount,
  });
  final String code;
  final String name;
  final DateTime lastUsedAt;
  final int accountCount;
}
