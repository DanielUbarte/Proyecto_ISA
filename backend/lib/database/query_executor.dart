import 'dart:async';

/// Representa una fila resultado de consulta SQL desacoplada del driver
/// para permitir pruebas unitarias e integración real con PostgreSQL.
class QueryResultRow {
  final Map<String, dynamic> columns;

  const QueryResultRow(this.columns);

  T? get<T>(String key) => columns[key] as T?;
}

/// Contrato común de ejecución SQL parametrizada.
abstract class DbExecutor {
  Future<List<QueryResultRow>> query(
    String sql, {
    Map<String, dynamic> parameters = const {},
  });

  Future<int> execute(
    String sql, {
    Map<String, dynamic> parameters = const {},
  });

  Future<T> runInTransaction<T>(Future<T> Function(DbExecutor tx) action);

  Future<bool> checkHealth();

  Future<void> close();
}
