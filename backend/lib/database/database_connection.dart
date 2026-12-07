import 'package:postgres/postgres.dart';
import '../config/env_config.dart';
import '../utils/app_exception.dart';
import 'query_executor.dart';

/// Administrador de pool de conexiones PostgreSQL usando consultas parametrizadas `Sql.named`.
/// Se conecta exclusivamente al puerto configurado (5433) sin exponer credenciales.
class PostgresDatabase implements DbExecutor {
  final Pool<void> _pool;

  PostgresDatabase._(this._pool);

  factory PostgresDatabase.fromConfig(EnvConfig config) {
    final sslMode = config.dbSslMode.toLowerCase() == 'require'
        ? SslMode.require
        : SslMode.disable;

    final pool = Pool<void>.withEndpoints(
      [
        Endpoint(
          host: config.dbHost,
          port: config.dbPort,
          database: config.dbName,
          username: config.dbUser,
          password: config.dbPassword,
        ),
      ],
      settings: PoolSettings(
        maxConnectionCount: 10,
        sslMode: sslMode,
        connectTimeout: const Duration(seconds: 5),
        queryTimeout: const Duration(seconds: 15),
      ),
    );

    return PostgresDatabase._(pool);
  }

  /// Verifica conectividad real al arranque ejecutando `SELECT version()`.
  Future<Map<String, String>> verifyConnection() async {
    try {
      final rows = await query(
        'SELECT version() AS server_version, current_database() AS db_name, current_user AS db_user',
      );
      if (rows.isEmpty) {
        throw const ServiceUnavailableException(
            'PostgreSQL respondió sin metadatos de versión.');
      }
      final row = rows.first.columns;
      return {
        'serverVersion': row['server_version']?.toString() ?? 'unknown',
        'database': row['db_name']?.toString() ?? 'unknown',
        'user': row['db_user']?.toString() ?? 'unknown',
      };
    } catch (e) {
      throw ServiceUnavailableException(
          'Error conectando con PostgreSQL: ${e.runtimeType}');
    }
  }

  @override
  Future<List<QueryResultRow>> query(
    String sql, {
    Map<String, dynamic> parameters = const {},
  }) async {
    try {
      final result = await _pool.execute(
        Sql.named(sql),
        parameters: parameters,
      );
      return result
          .map((row) => QueryResultRow(row.toColumnMap()))
          .toList(growable: false);
    } on ServerException catch (e) {
      throw _mapPostgresError(e);
    }
  }

  @override
  Future<int> execute(
    String sql, {
    Map<String, dynamic> parameters = const {},
  }) async {
    try {
      final result = await _pool.execute(
        Sql.named(sql),
        parameters: parameters,
      );
      return result.affectedRows;
    } on ServerException catch (e) {
      throw _mapPostgresError(e);
    }
  }

  @override
  Future<T> runInTransaction<T>(Future<T> Function(DbExecutor tx) action) async {
    try {
      return await _pool.runTx((session) async {
        final txExecutor = _SessionTxExecutor(session);
        return await action(txExecutor);
      });
    } on ServerException catch (e) {
      throw _mapPostgresError(e);
    }
  }

  @override
  Future<bool> checkHealth() async {
    try {
      final result = await _pool.execute('SELECT 1');
      return result.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> close() async {
    await _pool.close();
  }

  static AppException _mapPostgresError(ServerException e) {
    // 23505 = unique_violation, 23503 = foreign_key_violation,
    // 23514 = check_violation, 42501 = insufficient_privilege
    switch (e.code) {
      case '23505':
        return const ConflictException('Ya existe un registro duplicado.');
      case '23503':
        return const ValidationException(
            'Referencia inválida a un registro relacionado inexistente.');
      case '23514':
        return const ValidationException(
            'Los datos incumplen las restricciones académicas definidas.');
      case '42501':
        return ForbiddenException(
          'Permisos insuficientes en PostgreSQL (SQLSTATE ${e.code}): ${e.message}',
        );
      default:
        return AppException(
          statusCode: 500,
          code: 'DATABASE_ERROR',
          message:
              'Error de base de datos (SQLSTATE ${e.code}): ${e.message}',
        );
    }
  }
}

class _SessionTxExecutor implements DbExecutor {
  final TxSession _session;

  _SessionTxExecutor(this._session);

  @override
  Future<List<QueryResultRow>> query(
    String sql, {
    Map<String, dynamic> parameters = const {},
  }) async {
    try {
      final result = await _session.execute(
        Sql.named(sql),
        parameters: parameters,
      );
      return result
          .map((row) => QueryResultRow(row.toColumnMap()))
          .toList(growable: false);
    } on ServerException catch (e) {
      throw PostgresDatabase._mapPostgresError(e);
    }
  }

  @override
  Future<int> execute(
    String sql, {
    Map<String, dynamic> parameters = const {},
  }) async {
    try {
      final result = await _session.execute(
        Sql.named(sql),
        parameters: parameters,
      );
      return result.affectedRows;
    } on ServerException catch (e) {
      throw PostgresDatabase._mapPostgresError(e);
    }
  }

  @override
  Future<T> runInTransaction<T>(Future<T> Function(DbExecutor tx) action) =>
      action(this);

  @override
  Future<bool> checkHealth() async => true;

  @override
  Future<void> close() async {}
}
