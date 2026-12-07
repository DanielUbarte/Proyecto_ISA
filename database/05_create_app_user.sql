-- ============================================================================
-- Panamá Histórica - Fase 5: Usuario de Aplicación con Privilegios Mínimos
-- Archivo: database/05_create_app_user.sql
-- Base de datos: panama_historica_db (PostgreSQL 19.0, puerto 5433)
--
-- INSTRUCCIONES DE EJECUCIÓN SEGURA (sin contraseñas en el archivo):
-- Opción A (interactiva, recomendada para no dejar la clave en el historial):
--   "C:\Program Files\PostgreSQL\19\bin\psql.exe" -h localhost -p 5433 -U postgres -d panama_historica_db -f database\05_create_app_user.sql
--
-- Opción B (pasando variable psql):
--   "C:\Program Files\PostgreSQL\19\bin\psql.exe" -h localhost -p 5433 -U postgres -d panama_historica_db -v app_password="SU_CLAVE_SEGURA_AQUI" -f database\05_create_app_user.sql
-- ============================================================================

\if :{?app_password}
\else
\prompt 'Ingrese la contraseña local para el rol panama_app_user (mínimo 8 caracteres): ' app_password
\endif

SELECT set_config('panama.app_password', :'app_password', false);

DO $$
DECLARE
    v_pwd TEXT := current_setting('panama.app_password', true);
BEGIN
    IF v_pwd IS NULL OR LENGTH(TRIM(v_pwd)) < 8 THEN
        RAISE EXCEPTION 'La contraseña para panama_app_user debe tener al menos 8 caracteres.';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'panama_app_user') THEN
        EXECUTE format(
            'CREATE ROLE panama_app_user WITH LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT PASSWORD %L',
            v_pwd
        );
    ELSE
        EXECUTE format(
            'ALTER ROLE panama_app_user WITH LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT PASSWORD %L',
            v_pwd
        );
    END IF;
END $$;

RESET panama.app_password;

-- Privilegios mínimos sobre la base de datos y el esquema (sin permisos DDL ni superusuario)
GRANT CONNECT ON DATABASE panama_historica_db TO panama_app_user;
GRANT USAGE ON SCHEMA public TO panama_app_user;
REVOKE CREATE ON SCHEMA public FROM panama_app_user;

-- 1. Tablas de catálogo RBAC y currículo base (4): solo lectura
GRANT SELECT ON TABLE
    roles,
    permissions,
    role_permissions,
    modules
TO panama_app_user;

-- 2. Secciones temáticas (1): lectura, creación y actualización por docentes
GRANT SELECT, INSERT, UPDATE ON TABLE
    module_sections
TO panama_app_user;

-- 3. Identidad, perfiles, ajustes y sesiones (5): sin DELETE masivo ni TRUNCATE
GRANT SELECT, INSERT, UPDATE ON TABLE
    users,
    student_profiles,
    teacher_profiles,
    user_settings,
    user_sessions
TO panama_app_user;

-- 4. Tablas operativas de documentos, chunks RAG, evaluaciones, progreso y actividades (7)
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE
    educational_documents,
    rag_document_chunks,
    academic_evaluations,
    evaluation_results,
    student_reading_progress,
    student_module_progress,
    student_activities
TO panama_app_user;
