import 'dart:io';
import 'package:panama_historica_backend/config/env_config.dart';
import 'package:panama_historica_backend/database/database_connection.dart';
import 'package:panama_historica_backend/repositories/document_repository.dart';
import 'package:panama_historica_backend/repositories/evaluation_repository.dart';
import 'package:panama_historica_backend/repositories/user_repository.dart';
import 'package:panama_historica_backend/utils/password_hasher.dart';
import 'package:test/test.dart';

class _TestRollbackMarker implements Exception {
  const _TestRollbackMarker();
}

/// Prueba real contra PostgreSQL 19.0 en puerto 5433 (`panama_historica_db`)
/// utilizando el usuario de privilegios mínimos configurado en `backend/.env`.
void main() {
  final envExists = File('.env').existsSync() || File('backend/.env').existsSync();
  final config = EnvConfig.load(envPath: '.env');
  final hasCredentials = config.dbPassword.trim().isNotEmpty;

  final skipReason = (!envExists && !hasCredentials)
      ? 'Requiere configurar DB_PASSWORD en backend/.env para conectar a PostgreSQL 5433'
      : (config.dbPassword.trim().isEmpty
          ? 'DB_PASSWORD está vacío en backend/.env'
          : null);

  test(
    'Conexión real y verificación CRUD parametrizado en PostgreSQL 19.0 (puerto 5433)',
    () async {
      final db = PostgresDatabase.fromConfig(config);
      try {
        final info = await db.verifyConnection();
        expect(info['database'], 'panama_historica_db');
        expect(info['serverVersion'], contains('PostgreSQL'));

        // 1. Verificar que las 17 tablas reales existan
        final tablesRows = await db.query(
          "SELECT table_name FROM information_schema.tables WHERE table_schema = 'public'",
        );
        final tableNames = tablesRows
            .map((r) => r.columns['table_name'] as String)
            .toSet();
        expect(
          tableNames,
          containsAll([
            'academic_evaluations',
            'educational_documents',
            'evaluation_results',
            'module_sections',
            'modules',
            'permissions',
            'rag_document_chunks',
            'role_permissions',
            'roles',
            'student_activities',
            'student_module_progress',
            'student_profiles',
            'student_reading_progress',
            'teacher_profiles',
            'user_sessions',
            'user_settings',
            'users',
          ]),
        );

        final docRepo = DocumentRepository(db);
        final modules = await docRepo.listModules();
        expect(modules, isNotEmpty);

        // 2. Prueba transaccional aislada con ROLLBACK automático para tablas sin privilegio DELETE
        //    (users, student_profiles, user_settings) respetando el principio de mínimo privilegio.
        final ts = DateTime.now().microsecondsSinceEpoch;
        final testEmail = 'test_pg_$ts@academia.edu.pa';
        final testUserId = 'usr_tx_test_$ts';

        try {
          await db.runInTransaction((tx) async {
            final txUserRepo = UserRepository(tx);
            final txEvalRepo = EvaluationRepository(tx);

            final createdUser = await txUserRepo.createStudentUser(
              userId: testUserId,
              fullName: 'Estudiante Verificación PG',
              email: testEmail,
              passwordHash:
                  PasswordHasher.hashPassword('ClaveTest123', iterations: 2000),
              grade: '11° Grado',
            );
            expect(createdUser.email, testEmail);

            final found = await txUserRepo.findAuthUserByEmail(testEmail);
            expect(found?.user.id, testUserId);

            final updatedProfile = await txUserRepo.updateUserProfile(
              userId: testUserId,
              fullName: 'Estudiante Verificación Actualizado',
            );
            expect(updatedProfile?.name, 'Estudiante Verificación Actualizado');

            final result = await txEvalRepo.upsertEvaluationResult(
              evaluationId: 'eval_tx_test_$ts',
              resultId: 'res_tx_test_$ts',
              sectionId: 'sec_01',
              teacherId: 'doc_001',
              studentId: testUserId,
              activityTitle: 'Verificación Integridad PG $ts',
              score: 88.5,
              observations: 'Prueba transaccional aislada',
            );
            expect(result.score, 88.5);

            // Forzar ROLLBACK limpio al concluir las aserciones en PostgreSQL
            throw const _TestRollbackMarker();
          });
        } on _TestRollbackMarker {
          // Rollback esperado: no deja filas residuales ni requiere DELETE en tabla users
        }

        final afterRollback = await UserRepository(db).findAuthUserByEmail(testEmail);
        expect(afterRollback, isNull);

        // 3. Prueba real confirmada (INSERT -> SELECT -> UPDATE -> DELETE) sobre tablas
        //    operativas donde panama_app_user posee privilegios CRUD completos.
        final teacherRows = await db.query(
          'SELECT teacher_id FROM teacher_profiles ORDER BY teacher_id LIMIT 1',
        );
        final studentRows = await db.query(
          "SELECT student_id FROM student_profiles WHERE student_id NOT LIKE 'usr_test_%' ORDER BY student_id LIMIT 1",
        );
        expect(teacherRows, isNotEmpty);
        expect(studentRows, isNotEmpty);

        final teacherId = teacherRows.first.columns['teacher_id'] as String;
        final studentId = studentRows.first.columns['student_id'] as String;

        final testDocId = 'doc_live_test_$ts';
        final insertedDoc = await docRepo.insertDocument(
          documentId: testDocId,
          sectionId: 'sec_01',
          teacherId: teacherId,
          fileName: 'test_live_$ts.pdf',
          title: 'Documento Prueba Live $ts',
          description: 'Registro temporal de prueba PostgreSQL',
          author: 'Auditoría Técnica',
          publicationStatus: 'draft',
          filePath: '/tmp/test_live_$ts.pdf',
          storageOrigin: 'device_local',
          fileType: 'pdf',
          fileSizeBytes: 2048,
          isStaticAsset: false,
          isIndexed: false,
        );
        expect(insertedDoc.id, testDocId);

        final updatedDoc = await docRepo.updateDocument(
          documentId: testDocId,
          publicationStatus: 'published',
        );
        expect(updatedDoc?.status, 'published');

        final deletedDoc = await docRepo.deleteDocument(testDocId);
        expect(deletedDoc, isTrue);

        final evalRepo = EvaluationRepository(db);
        final evalResult = await evalRepo.upsertEvaluationResult(
          evaluationId: 'eval_live_$ts',
          resultId: 'res_live_$ts',
          sectionId: 'sec_01',
          teacherId: teacherId,
          studentId: studentId,
          activityTitle: 'Prueba CRUD Live $ts',
          score: 91.0,
          observations: 'Inserción real confirmada',
        );
        expect(evalResult.score, 91.0);

        final updatedResult = await evalRepo.updateResultById(
          resultId: evalResult.id,
          teacherId: teacherId,
          score: 94.5,
          observations: 'Actualización real confirmada',
        );
        expect(updatedResult?.score, 94.5);

        final deletedResult = await evalRepo.deleteResultById(evalResult.id);
        expect(deletedResult, isTrue);

        await db.execute(
          'DELETE FROM academic_evaluations WHERE evaluation_id = @id',
          parameters: {'id': evalResult.evaluationId},
        );
      } finally {
        await db.close();
      }
    },
    skip: skipReason,
  );
}
