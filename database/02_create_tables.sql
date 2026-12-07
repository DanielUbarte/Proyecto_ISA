-- ============================================================================
-- Panamá Histórica - Fase 2/3: Definición de Tablas (3FN)
-- Archivo: database/02_create_tables.sql
-- Base de datos: panama_historica_db
-- Nota: Las claves foráneas e índices se definen en 03_relationships_indexes.sql
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. Roles del sistema (RBAC)
-- Respaldado en código: UserRole { student, teacher } (lib/models/user_model.dart)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS roles (
    role_id       VARCHAR(32)  PRIMARY KEY,
    code          VARCHAR(32)  NOT NULL UNIQUE,
    display_name  VARCHAR(60)  NOT NULL,
    description   TEXT         NOT NULL DEFAULT '',
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ----------------------------------------------------------------------------
-- 2. Permisos granulares del sistema
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS permissions (
    permission_id VARCHAR(48)  PRIMARY KEY,
    code          VARCHAR(64)  NOT NULL UNIQUE,
    description   TEXT         NOT NULL DEFAULT '',
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ----------------------------------------------------------------------------
-- 3. Tabla puente Roles - Permisos (N:M)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS role_permissions (
    role_id       VARCHAR(32)  NOT NULL,
    permission_id VARCHAR(48)  NOT NULL,
    assigned_at   TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (role_id, permission_id)
);

-- ----------------------------------------------------------------------------
-- 4. Usuarios base (identidad común y autenticación)
-- Respaldado en código: UserModel & AuthService
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS users (
    user_id       VARCHAR(64)  PRIMARY KEY,
    role_id       VARCHAR(32)  NOT NULL,
    full_name     VARCHAR(150) NOT NULL,
    email         VARCHAR(180) NOT NULL UNIQUE,
    password_hash TEXT         NOT NULL,
    institution   VARCHAR(180) NOT NULL DEFAULT 'Academia Panamá',
    avatar_url    TEXT         NOT NULL DEFAULT '',
    device_in_use VARCHAR(150) NOT NULL DEFAULT '',
    is_active     BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_users_email_format CHECK (POSITION('@' IN email) > 1),
    CONSTRAINT chk_users_name_not_empty CHECK (LENGTH(TRIM(full_name)) > 0)
);

-- ----------------------------------------------------------------------------
-- 5. Módulos históricos curriculares
-- Respaldado en código: ModuleModel (lib/models/module_model.dart)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS modules (
    module_id          VARCHAR(64)  PRIMARY KEY,
    code               VARCHAR(32)  NOT NULL UNIQUE,
    title              VARCHAR(180) NOT NULL,
    description        TEXT         NOT NULL DEFAULT '',
    category           VARCHAR(120) NOT NULL DEFAULT 'Historia de Panamá',
    estimated_duration VARCHAR(40)  NOT NULL DEFAULT '4h 00m',
    estimated_size     VARCHAR(40)  NOT NULL DEFAULT '0 MB',
    banner_image_path  TEXT         NOT NULL DEFAULT '',
    is_active          BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at         TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ----------------------------------------------------------------------------
-- 6. Secciones temáticas por módulo
-- Respaldado en código: DocumentStorageService.getSectionsForModule
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS module_sections (
    section_id  VARCHAR(80)  PRIMARY KEY,
    module_id   VARCHAR(64)  NOT NULL,
    title       VARCHAR(180) NOT NULL,
    sort_order  INTEGER      NOT NULL DEFAULT 1,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_module_sections_module_title UNIQUE (module_id, title),
    CONSTRAINT chk_module_sections_order CHECK (sort_order >= 1)
);

-- ----------------------------------------------------------------------------
-- 7. Perfiles de estudiantes (subtipo 1:1 con users)
-- Respaldado en código: UserModel & StudentTrackingModel
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS student_profiles (
    student_id        VARCHAR(64)  PRIMARY KEY,
    grade             VARCHAR(40)  NOT NULL DEFAULT '11° Grado',
    section           VARCHAR(40)  NOT NULL DEFAULT 'Sección A',
    academic_level    INTEGER      NOT NULL DEFAULT 1,
    level_title       VARCHAR(120) NOT NULL DEFAULT 'Historiador Inicial Nivel 1',
    total_study_hours NUMERIC(6,2) NOT NULL DEFAULT 0.00,
    tracking_status   VARCHAR(20)  NOT NULL DEFAULT 'Activo',
    active_module_id  VARCHAR(64)  NULL,
    last_active_at    TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_student_level CHECK (academic_level >= 1),
    CONSTRAINT chk_student_hours CHECK (total_study_hours >= 0.00),
    CONSTRAINT chk_student_status CHECK (tracking_status IN ('Activo', 'Inactivo'))
);

-- ----------------------------------------------------------------------------
-- 8. Perfiles de docentes (subtipo 1:1 con users)
-- Respaldado en código: UserModel.mockTeacher & AuthService._authorizedTeachers
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS teacher_profiles (
    teacher_id         VARCHAR(64)  PRIMARY KEY,
    department         VARCHAR(180) NOT NULL DEFAULT 'Departamento de Ciencias Sociales e Historia',
    academic_title     VARCHAR(180) NOT NULL DEFAULT 'Docente Autorizado',
    is_meduca_verified BOOLEAN      NOT NULL DEFAULT FALSE,
    verified_at        TIMESTAMPTZ  NULL
);

-- ----------------------------------------------------------------------------
-- 9. Documentos históricos (metadatos y rutas; SIN almacenamiento binario BLOB)
-- Respaldado en código: EducationalDocumentModel & DocumentStorageService
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS educational_documents (
    document_id        VARCHAR(80)  PRIMARY KEY,
    section_id         VARCHAR(80)  NOT NULL,
    teacher_id         VARCHAR(64)  NOT NULL,
    file_name          VARCHAR(255) NOT NULL,
    title              VARCHAR(220) NOT NULL,
    description        TEXT         NOT NULL DEFAULT '',
    author             VARCHAR(200) NOT NULL,
    publication_status VARCHAR(20)  NOT NULL DEFAULT 'draft',
    file_path          TEXT         NOT NULL,
    storage_origin     VARCHAR(30)  NOT NULL DEFAULT 'app_asset',
    file_type          VARCHAR(20)  NOT NULL,
    file_size_bytes    BIGINT       NOT NULL,
    is_static_asset    BOOLEAN      NOT NULL DEFAULT FALSE,
    is_indexed         BOOLEAN      NOT NULL DEFAULT FALSE,
    created_at         TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at         TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_doc_status CHECK (publication_status IN ('draft', 'published', 'archived')),
    CONSTRAINT chk_doc_storage_origin CHECK (storage_origin IN ('app_asset', 'device_local', 'server_storage')),
    CONSTRAINT chk_doc_file_type CHECK (file_type IN ('pdf', 'image')),
    CONSTRAINT chk_doc_file_size CHECK (file_size_bytes > 0 AND file_size_bytes <= 26214400),
    CONSTRAINT uq_doc_section_title UNIQUE (section_id, title),
    CONSTRAINT uq_doc_section_filename UNIQUE (section_id, file_name)
);

-- ----------------------------------------------------------------------------
-- 10. Fragmentos de documentos para el Historiador IA (RAG dinámico)
-- Respaldado en código: DocumentChunk & DocumentIndexerService
-- Nota: Los chunks estáticos base permanecen en assets/.../indexed_chunks.json
--       para evitar duplicación innecesaria.
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS rag_document_chunks (
    chunk_id      VARCHAR(120) PRIMARY KEY,
    document_id   VARCHAR(80)  NOT NULL,
    section_title VARCHAR(180) NOT NULL,
    page_number   INTEGER      NOT NULL DEFAULT 1,
    chunk_index   INTEGER      NOT NULL DEFAULT 1,
    chunk_text    TEXT         NOT NULL,
    search_vector TSVECTOR     GENERATED ALWAYS AS (
        to_tsvector('spanish', COALESCE(section_title, '') || ' ' || COALESCE(chunk_text, ''))
    ) STORED,
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_chunk_page CHECK (page_number >= 1),
    CONSTRAINT chk_chunk_index CHECK (chunk_index >= 1),
    CONSTRAINT chk_chunk_text_not_empty CHECK (LENGTH(TRIM(chunk_text)) > 0),
    CONSTRAINT uq_rag_doc_page_idx UNIQUE (document_id, page_number, chunk_index)
);

-- ----------------------------------------------------------------------------
-- 11. Evaluaciones académicas (definición de actividad evaluada - 3FN)
-- Respaldado en código: AcademicEvaluationModel & EvaluationStorageService
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS academic_evaluations (
    evaluation_id  VARCHAR(80)  PRIMARY KEY,
    section_id     VARCHAR(80)  NOT NULL,
    teacher_id     VARCHAR(64)  NOT NULL,
    activity_title VARCHAR(220) NOT NULL,
    max_score      NUMERIC(5,2) NOT NULL DEFAULT 100.00,
    passing_score  NUMERIC(5,2) NOT NULL DEFAULT 71.00,
    created_at     TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_eval_scores CHECK (max_score > 0 AND passing_score >= 0 AND passing_score <= max_score),
    CONSTRAINT uq_eval_section_activity UNIQUE (section_id, activity_title)
);

-- ----------------------------------------------------------------------------
-- 12. Resultados de evaluaciones por estudiante
-- Respaldado en código: AcademicEvaluationModel (score 0-100, observations)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS evaluation_results (
    result_id     VARCHAR(80)  PRIMARY KEY,
    evaluation_id VARCHAR(80)  NOT NULL,
    student_id    VARCHAR(64)  NOT NULL,
    teacher_id    VARCHAR(64)  NOT NULL,
    score         NUMERIC(5,2) NOT NULL,
    observations  TEXT         NOT NULL DEFAULT '',
    evaluated_at  TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_result_score_range CHECK (score >= 0.00 AND score <= 100.00),
    CONSTRAINT uq_result_eval_student UNIQUE (evaluation_id, student_id)
);

-- ----------------------------------------------------------------------------
-- 13. Progreso de lectura de materiales/documentos por estudiante
-- Respaldado en código: ProgressService (viewed_ids, last_opened, pdf_page)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS student_reading_progress (
    reading_progress_id VARCHAR(96) PRIMARY KEY,
    student_id          VARCHAR(64) NOT NULL,
    document_id         VARCHAR(80) NOT NULL,
    is_viewed           BOOLEAN     NOT NULL DEFAULT FALSE,
    last_pdf_page       INTEGER     NOT NULL DEFAULT 1,
    last_opened_at      TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_reading_pdf_page CHECK (last_pdf_page >= 1),
    CONSTRAINT uq_reading_student_doc UNIQUE (student_id, document_id)
);

-- ----------------------------------------------------------------------------
-- 14. Progreso agregado y disponibilidad offline por módulo histórico
-- Respaldado en código: StudentTrackingModel.moduleProgress & DownloadService
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS student_module_progress (
    module_progress_id    VARCHAR(96)  PRIMARY KEY,
    student_id            VARCHAR(64)  NOT NULL,
    module_id             VARCHAR(64)  NOT NULL,
    completion_ratio      NUMERIC(4,3) NOT NULL DEFAULT 0.000,
    is_offline_downloaded BOOLEAN      NOT NULL DEFAULT FALSE,
    updated_at            TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_module_completion_ratio CHECK (completion_ratio >= 0.000 AND completion_ratio <= 1.000),
    CONSTRAINT uq_student_module_prog UNIQUE (student_id, module_id)
);

-- ----------------------------------------------------------------------------
-- 15. Bitácora de actividades de estudiantes e interacciones con Historiador IA
-- Respaldado en código: StudentProgressModel, RecentActivityModel, StudentTrackingModel
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS student_activities (
    activity_id      VARCHAR(96)  PRIMARY KEY,
    student_id       VARCHAR(64)  NOT NULL,
    module_id        VARCHAR(64)  NULL,
    document_id      VARCHAR(80)  NULL,
    activity_type    VARCHAR(32)  NOT NULL,
    title            VARCHAR(250) NOT NULL,
    detail_text      TEXT         NOT NULL DEFAULT '',
    duration_minutes INTEGER      NOT NULL DEFAULT 0,
    score_label      VARCHAR(40)  NOT NULL DEFAULT '',
    occurred_at      TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_activity_type CHECK (
        activity_type IN ('reading', 'quiz', 'historian_query', 'tts_narration', 'module_study')
    ),
    CONSTRAINT chk_activity_duration CHECK (duration_minutes >= 0)
);

-- ----------------------------------------------------------------------------
-- 16. Configuraciones de usuario y accesibilidad TTS
-- Respaldado en código: SettingsScreen & TTSService
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS user_settings (
    user_id               VARCHAR(64) PRIMARY KEY,
    notifications_enabled BOOLEAN     NOT NULL DEFAULT TRUE,
    auto_download_wifi    BOOLEAN     NOT NULL DEFAULT TRUE,
    dark_mode             BOOLEAN     NOT NULL DEFAULT FALSE,
    tts_enabled           BOOLEAN     NOT NULL DEFAULT TRUE,
    tts_voice             VARCHAR(64) NOT NULL DEFAULT 'Español panameño',
    text_size             VARCHAR(20) NOT NULL DEFAULT 'Normal',
    updated_at            TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_text_size CHECK (text_size IN ('Normal', 'A+', 'Grande'))
);

-- ----------------------------------------------------------------------------
-- 17. Sesiones activas de autenticación (control y revocación de tokens)
-- Requerido en Fase 5: Manejo de sesiones y autenticación segura
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS user_sessions (
    session_id   VARCHAR(80)  PRIMARY KEY,
    user_id      VARCHAR(64)  NOT NULL,
    token_hash   TEXT         NOT NULL,
    device_info  VARCHAR(150) NOT NULL DEFAULT '',
    expires_at   TIMESTAMPTZ  NOT NULL,
    revoked_at   TIMESTAMPTZ  NULL,
    created_at   TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP
);
