-- ============================================================================
-- Panamá Histórica - Fase 3: Creación segura de la base de datos
-- Archivo: database/01_create_database.sql
-- Motor objetivo: PostgreSQL 18 (localhost:5432)
-- Nota de seguridad: No incluye contraseñas reales ni elimina bases existentes.
-- ============================================================================

SELECT 'CREATE DATABASE panama_historica_db WITH ENCODING ''UTF8'' TEMPLATE template0'
WHERE NOT EXISTS (
    SELECT 1 FROM pg_database WHERE datname = 'panama_historica_db'
)\gexec

COMMENT ON DATABASE panama_historica_db IS
    'Base de datos relacional normalizada (3FN) para la plataforma educativa Panamá Histórica.';
