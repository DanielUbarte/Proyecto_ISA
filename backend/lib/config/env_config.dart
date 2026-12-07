import 'dart:io';
import 'package:dotenv/dotenv.dart';

/// Configuración centralizada del backend cargada desde variables de entorno (.env).
/// Nunca incluye credenciales reales en el código fuente ni utiliza el puerto 5432.
class EnvConfig {
  final String dbHost;
  final int dbPort;
  final String dbName;
  final String dbUser;
  final String dbPassword;
  final String dbSslMode;
  final String serverHost;
  final int serverPort;
  final String jwtSecret;
  final int tokenTtlHours;

  const EnvConfig({
    required this.dbHost,
    required this.dbPort,
    required this.dbName,
    required this.dbUser,
    required this.dbPassword,
    required this.dbSslMode,
    required this.serverHost,
    required this.serverPort,
    required this.jwtSecret,
    required this.tokenTtlHours,
  });

  /// Carga la configuración desde [envPath] (por defecto `.env`) y variables del sistema.
  factory EnvConfig.load({
    String envPath = '.env',
    Map<String, String>? overrides,
  }) {
    final env = DotEnv(includePlatformEnvironment: true, quiet: true);
    if (File(envPath).existsSync()) {
      env.load([envPath]);
    } else if (envPath == '.env' && File('backend/.env').existsSync()) {
      env.load(['backend/.env']);
    }

    String read(String key, [String fallback = '']) {
      if (overrides != null && overrides.containsKey(key)) {
        return overrides[key] ?? fallback;
      }
      return env[key] ?? Platform.environment[key] ?? fallback;
    }

    final parsedPort = int.tryParse(read('DB_PORT', '5433')) ?? 5433;
    if (parsedPort == 5432) {
      throw StateError(
        'Configuración inválida: el puerto 5432 está restringido. '
        'Utilice obligatoriamente DB_PORT=5433 para PostgreSQL 19.0.',
      );
    }

    final serverPort = int.tryParse(read('SERVER_PORT', '8080')) ?? 8080;
    final ttlHours = int.tryParse(read('TOKEN_TTL_HOURS', '24')) ?? 24;

    return EnvConfig(
      dbHost: read('DB_HOST', 'localhost'),
      dbPort: parsedPort,
      dbName: read('DB_NAME', 'panama_historica_db'),
      dbUser: read('DB_USER', 'panama_app_user'),
      dbPassword: read('DB_PASSWORD', ''),
      dbSslMode: read('DB_SSL_MODE', 'disable'),
      serverHost: read('SERVER_HOST', '0.0.0.0'),
      serverPort: serverPort,
      jwtSecret: read('JWT_SECRET', ''),
      tokenTtlHours: ttlHours > 0 ? ttlHours : 24,
    );
  }

  /// Valida que los secretos mínimos existan antes de iniciar en producción/desarrollo.
  void validateForServerStart() {
    if (dbPassword.trim().isEmpty) {
      throw StateError(
        'DB_PASSWORD no está definido. Configure backend/.env con su contraseña local de PostgreSQL.',
      );
    }
    if (jwtSecret.trim().length < 32) {
      throw StateError(
        'JWT_SECRET debe configurarse en backend/.env con al menos 32 caracteres aleatorios.',
      );
    }
  }
}
