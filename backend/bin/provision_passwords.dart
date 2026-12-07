import 'dart:io';
import 'package:panama_historica_backend/config/env_config.dart';
import 'package:panama_historica_backend/database/database_connection.dart';
import 'package:panama_historica_backend/repositories/user_repository.dart';
import 'package:panama_historica_backend/utils/app_exception.dart';
import 'package:panama_historica_backend/utils/password_hasher.dart';

/// Utilidad CLI para aprovisionar hashes PBKDF2 seguros con salt individual
/// únicamente en cuentas pendientes (`__PROVISION_VIA_BACKEND__`).
///
/// Nunca sobrescribe cuentas ya aprovisionadas ni imprime contraseñas o hashes.
/// Ejecuta todas las actualizaciones dentro de una transacción PostgreSQL atómica.
Future<void> main(List<String> args) async {
  late final EnvConfig config;
  try {
    config = EnvConfig.load(envPath: '.env');
  } on StateError catch (e) {
    stderr.writeln('[ERROR] Configuración inválida: ${e.message}');
    exitCode = 1;
    return;
  }

  if (config.dbPassword.trim().isEmpty) {
    stderr.writeln('[ERROR] DB_PASSWORD no está configurado en backend/.env.');
    exitCode = 1;
    return;
  }

  if (config.dbPort != 5433) {
    stderr.writeln(
      '[ERROR] Puerto inválido (${config.dbPort}). Se requiere puerto 5433.',
    );
    exitCode = 1;
    return;
  }

  if (config.dbUser == 'postgres') {
    stderr.writeln(
      '[ERROR] No utilice el superusuario postgres. Configure DB_USER=panama_app_user en backend/.env.',
    );
    exitCode = 1;
    return;
  }

  final db = PostgresDatabase.fromConfig(config);

  try {
    final info = await db.verifyConnection();
    stdout.writeln(
      '[DB] Conectado a ${info['database']} como ${info['user']} '
      'en ${config.dbHost}:${config.dbPort}',
    );

    if (info['user'] != 'panama_app_user') {
      stderr.writeln(
        '[ERROR] El usuario conectado (${info['user']}) no corresponde a panama_app_user.',
      );
      exitCode = 1;
      return;
    }

    String? targetEmail;
    for (var i = 0; i < args.length - 1; i++) {
      if (args[i] == '--email') {
        targetEmail = args[i + 1].trim().toLowerCase();
      }
    }

    final dryRun = args.contains('--dry-run');
    final userRepo = UserRepository(db);

    if (dryRun) {
      final pending = await userRepo.findPendingProvisionUsers();
      stdout.writeln('[DRY-RUN] Cuentas pendientes detectadas: ${pending.length}');
      for (final row in pending) {
        stdout.writeln(
          ' - ${row['user_id']} (${row['role_code']}): ${row['email']}',
        );
      }
      return;
    }

    final password = _resolvePasswordFromEnvOrPrompt();
    if (password == null || password.length < 8 || password.length > 128) {
      stderr.writeln(
        '[ERROR] La contraseña temporal debe tener entre 8 y 128 caracteres.',
      );
      exitCode = 1;
      return;
    }

    final provisioned = await db.runInTransaction<List<String>>((tx) async {
      final txRepo = UserRepository(tx);

      if (targetEmail != null && targetEmail.isNotEmpty) {
        final user = await txRepo.findAuthUserByEmail(targetEmail);
        if (user == null) {
          throw NotFoundException('Usuario no encontrado: $targetEmail');
        }
        if (user.passwordHash != UserRepository.pendingProvisionMarker) {
          throw ConflictException(
            'La cuenta ${user.user.email} ya está aprovisionada y no será sobrescrita.',
          );
        }

        final hash = PasswordHasher.hashPassword(password);
        final updated = await txRepo.provisionPendingPasswordHash(
          user.user.id,
          hash,
        );
        if (updated != 1) {
          throw const ConflictException(
            'No se pudo aprovisionar la cuenta porque su estado ya cambió.',
          );
        }
        return ['${user.user.id} (${user.user.role}): ${user.user.email}'];
      }

      final pendingRows = await txRepo.findPendingProvisionUsers();
      if (pendingRows.isEmpty) {
        return const [];
      }

      final results = <String>[];
      for (final row in pendingRows) {
        final uid = row['user_id'] as String;
        final mail = row['email'] as String;
        final role = row['role_code'] as String;

        // Genera un hash PBKDF2 independiente con salt aleatorio único por usuario
        final individualHash = PasswordHasher.hashPassword(password);
        final updated = await txRepo.provisionPendingPasswordHash(
          uid,
          individualHash,
        );
        if (updated == 1) {
          results.add('$uid ($role): $mail');
        }
      }
      return results;
    });

    if (provisioned.isEmpty) {
      stdout.writeln(
        '[OK] No hay cuentas pendientes con marcador __PROVISION_VIA_BACKEND__. '
        'Ninguna cuenta existente fue modificada.',
      );
    } else {
      stdout.writeln(
        '[OK] ${provisioned.length} cuenta(s) aprovisionada(s) en transacción con hash PBKDF2 individual:',
      );
      for (final item in provisioned) {
        stdout.writeln(' - $item');
      }
    }
  } on AppException catch (e) {
    stderr.writeln('[ERROR] ${e.message}');
    exitCode = 1;
  } catch (e) {
    stderr.writeln(
      '[ERROR] Operación revertida por error controlado (${e.runtimeType}).',
    );
    exitCode = 1;
  } finally {
    await db.close();
  }
}

/// Lee la contraseña sin mostrarla en pantalla ni requerir parámetros en historial CLI.
String? _resolvePasswordFromEnvOrPrompt() {
  final envPwd = Platform.environment['PROVISION_DEFAULT_PASSWORD'];
  if (envPwd != null && envPwd.isNotEmpty) {
    return envPwd;
  }

  if (!stdin.hasTerminal) {
    return null;
  }

  stdout.write(
    'Ingrese contraseña temporal segura (mín. 8 caracteres, entrada oculta): ',
  );
  bool prevEcho = true;
  try {
    prevEcho = stdin.echoMode;
    stdin.echoMode = false;
    final line = stdin.readLineSync();
    stdout.writeln();
    return line;
  } finally {
    try {
      stdin.echoMode = prevEcho;
    } catch (_) {}
  }
}
