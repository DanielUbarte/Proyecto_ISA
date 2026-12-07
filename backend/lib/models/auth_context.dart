/// Contexto del usuario autenticado extraído del token JWT y validado en `user_sessions`.
class AuthContext {
  final String userId;
  final String roleCode; // 'student' | 'teacher'
  final String sessionId;
  final String fullName;
  final String email;
  final Set<String> permissions;

  const AuthContext({
    required this.userId,
    required this.roleCode,
    required this.sessionId,
    required this.fullName,
    required this.email,
    this.permissions = const {},
  });

  bool get isTeacher => roleCode == 'teacher';
  bool get isStudent => roleCode == 'student';
  bool hasPermission(String code) => permissions.contains(code);
}
