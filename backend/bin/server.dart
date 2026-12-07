import 'dart:io';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:panama_historica_backend/app_factory.dart';
import 'package:panama_historica_backend/config/env_config.dart';
import 'package:panama_historica_backend/database/database_connection.dart';

Future<void> main(List<String> args) async {
  final config = EnvConfig.load(envPath: '.env');
  config.validateForServerStart();

  final db = PostgresDatabase.fromConfig(config);

  try {
    final dbInfo = await db.verifyConnection();
    stdout.writeln(
      '[DB] Conectado a ${dbInfo['database']} como ${dbInfo['user']} '
      'en ${config.dbHost}:${config.dbPort}',
    );
    stdout.writeln('[DB] Motor: ${dbInfo['serverVersion']}');
  } catch (e) {
    stderr.writeln('[ERROR] No fue posible conectar con PostgreSQL 5433: $e');
    await db.close();
    exitCode = 1;
    return;
  }

  final handler = createBackendApplication(db: db, config: config);
  final server = await shelf_io.serve(
    handler,
    config.serverHost,
    config.serverPort,
  );

  stdout.writeln(
    '[API] Panamá Histórica Backend escuchando en '
    'http://${server.address.host}:${server.port}',
  );
  stdout.writeln('[API] Presione Ctrl+C para detener el servidor.');

  ProcessSignal.sigint.watch().listen((_) async {
    stdout.writeln('\n[API] Cerrando servidor y pool de conexiones PostgreSQL...');
    await server.close(force: false);
    await db.close();
    exit(0);
  });
}
