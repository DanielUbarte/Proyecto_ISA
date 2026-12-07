import 'package:panama_historica_backend/config/env_config.dart';
import 'package:panama_historica_backend/database/query_executor.dart';
import 'package:panama_historica_backend/repositories/user_repository.dart';
import 'package:panama_historica_backend/utils/app_exception.dart';
import 'package:panama_historica_backend/utils/jwt_service.dart';
import 'package:panama_historica_backend/utils/password_hasher.dart';
import 'package:panama_historica_backend/utils/validators.dart';
import 'package:test/test.dart';

void main() {
  group('Seguridad: Hash PBKDF2 y Salt Individual', () {
    test('Genera hashes distintos con salt único para la misma contraseña', () {
      const pwd = 'ClaveSeguraPanama1964!';
      final hash1 = PasswordHasher.hashPassword(pwd, iterations: 2000);
      final hash2 = PasswordHasher.hashPassword(pwd, iterations: 2000);

      expect(hash1, isNot(equals(hash2)));
      expect(hash1.startsWith('pbkdf2_sha256\$2000\$'), isTrue);
      expect(PasswordHasher.verifyPassword(pwd, hash1), isTrue);
      expect(PasswordHasher.verifyPassword(pwd, hash2), isTrue);
      expect(PasswordHasher.verifyPassword('ClaveIncorrecta', hash1), isFalse);
    });

    test('Rechaza hashes corruptos o con formato inválido', () {
      expect(PasswordHasher.verifyPassword('12345678', ''), isFalse);
      expect(
        PasswordHasher.verifyPassword('12345678', '__PROVISION_VIA_BACKEND__'),
        isFalse,
      );
      expect(
        PasswordHasher.verifyPassword('12345678', 'pbkdf2_sha256\$10\$a\$b'),
        isFalse,
      );
    });
  });

  group('Seguridad: Tokens Firmados JWT HS256', () {
    const secret = 'secreto_de_prueba_panama_historica_32bytes_minimo';
    final jwt = JwtService(secret: secret, tokenTtl: const Duration(hours: 2));

    test('Emite y verifica token válido preservando claims', () {
      final now = DateTime.utc(2026, 12, 6, 12, 0);
      final token = jwt.issueToken(
        userId: 'usr_001',
        roleCode: 'student',
        sessionId: 'ses_abc',
        now: now,
      );

      final claims = jwt.verifyToken(token, now: now.add(const Duration(minutes: 30)));
      expect(claims.userId, 'usr_001');
      expect(claims.roleCode, 'student');
      expect(claims.sessionId, 'ses_abc');
    });

    test('Rechaza token manipulado o expirado', () {
      final now = DateTime.utc(2026, 12, 6, 12, 0);
      final token = jwt.issueToken(
        userId: 'doc_001',
        roleCode: 'teacher',
        sessionId: 'ses_xyz',
        now: now,
      );

      final parts = token.split('.');
      final tampered = '${parts[0]}.${parts[1]}.invalidsig';
      expect(
        () => jwt.verifyToken(tampered, now: now),
        throwsA(isA<UnauthorizedException>()),
      );

      expect(
        () => jwt.verifyToken(token, now: now.add(const Duration(hours: 3))),
        throwsA(isA<UnauthorizedException>()),
      );
    });
  });

  group('Configuración y Validación de Datos', () {
    test('EnvConfig bloquea explícitamente el puerto restringido 5432', () {
      expect(
        () => EnvConfig.load(overrides: {'DB_PORT': '5432'}),
        throwsStateError,
      );
      final valid = EnvConfig.load(overrides: {'DB_PORT': '5433'});
      expect(valid.dbPort, 5433);
    });

    test('Validators valida calificaciones (0..100), correos y contraseñas', () {
      expect(Validators.requireScore({'score': 95}), 95.0);
      expect(
        () => Validators.requireScore({'score': 101}),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => Validators.requireScore({'score': -1}),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => Validators.requireValidEmail({'email': 'correo_invalido'}),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => Validators.requirePassword({'password': '123'}),
        throwsA(isA<ValidationException>()),
      );
    });

    test('UserRepository.provisionPendingPasswordHash solo actualiza marcador pendiente', () async {
      final capturedSql = <String>[];
      final repo = UserRepository(_SpyDbExecutor(capturedSql));

      final affected = await repo.provisionPendingPasswordHash(
        'usr_001',
        PasswordHasher.hashPassword('ClaveTemporal123', iterations: 1500),
      );

      expect(affected, 0);
      expect(
        capturedSql.single,
        contains('AND password_hash = @marker'),
      );
    });
  });
}

class _SpyDbExecutor implements DbExecutor {
  final List<String> capturedSql;
  _SpyDbExecutor(this.capturedSql);

  @override
  Future<int> execute(String sql, {Map<String, dynamic> parameters = const {}}) async {
    capturedSql.add(sql);
    return parameters['marker'] == UserRepository.pendingProvisionMarker ? 0 : 1;
  }

  @override
  Future<List<QueryResultRow>> query(String sql, {Map<String, dynamic> parameters = const {}}) async =>
      const [];

  @override
  Future<T> runInTransaction<T>(Future<T> Function(DbExecutor tx) action) => action(this);

  @override
  Future<bool> checkHealth() async => true;

  @override
  Future<void> close() async {}
}
