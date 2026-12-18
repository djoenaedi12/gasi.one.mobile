final class LoginNotice {
  const LoginNotice({
    required this.id,
    required this.version,
    required this.subject,
    required this.content,
  });

  final int id;
  final int version;
  final String subject;
  final String content;
}
