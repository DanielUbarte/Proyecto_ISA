-- ============================================================================
-- Panamá Histórica - Fase 2/3: Relaciones (FKs) e Índices de Rendimiento
-- Archivo: database/03_relationships_indexes.sql
-- Base de datos: panama_historica_db
-- ============================================================================

DO $$
BEGIN
    -- role_permissions -> roles, permissions
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_role_permissions_role') THEN
        ALTER TABLE role_permissions
            ADD CONSTRAINT fk_role_permissions_role
            FOREIGN KEY (role_id) REFERENCES roles(role_id)
            ON UPDATE CASCADE ON DELETE CASCADE;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_role_permissions_permission') THEN
        ALTER TABLE role_permissions
            ADD CONSTRAINT fk_role_permissions_permission
            FOREIGN KEY (permission_id) REFERENCES permissions(permission_id)
            ON UPDATE CASCADE ON DELETE CASCADE;
    END IF;

    -- users -> roles
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_users_role') THEN
        ALTER TABLE users
            ADD CONSTRAINT fk_users_role
            FOREIGN KEY (role_id) REFERENCES roles(role_id)
            ON UPDATE CASCADE ON DELETE RESTRICT;
    END IF;

    -- module_sections -> modules
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_module_sections_module') THEN
        ALTER TABLE module_sections
            ADD CONSTRAINT fk_module_sections_module
            FOREIGN KEY (module_id) REFERENCES modules(module_id)
            ON UPDATE CASCADE ON DELETE CASCADE;
    END IF;

    -- student_profiles -> users, modules
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_student_profiles_user') THEN
        ALTER TABLE student_profiles
            ADD CONSTRAINT fk_student_profiles_user
            FOREIGN KEY (student_id) REFERENCES users(user_id)
            ON UPDATE CASCADE ON DELETE CASCADE;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_student_profiles_active_module') THEN
        ALTER TABLE student_profiles
            ADD CONSTRAINT fk_student_profiles_active_module
            FOREIGN KEY (active_module_id) REFERENCES modules(module_id)
            ON UPDATE CASCADE ON DELETE SET NULL;
    END IF;

    -- teacher_profiles -> users
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_teacher_profiles_user') THEN
        ALTER TABLE teacher_profiles
            ADD CONSTRAINT fk_teacher_profiles_user
            FOREIGN KEY (teacher_id) REFERENCES users(user_id)
            ON UPDATE CASCADE ON DELETE CASCADE;
    END IF;

    -- educational_documents -> module_sections, teacher_profiles
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_documents_section') THEN
        ALTER TABLE educational_documents
            ADD CONSTRAINT fk_documents_section
            FOREIGN KEY (section_id) REFERENCES module_sections(section_id)
            ON UPDATE CASCADE ON DELETE RESTRICT;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_documents_teacher') THEN
        ALTER TABLE educational_documents
            ADD CONSTRAINT fk_documents_teacher
            FOREIGN KEY (teacher_id) REFERENCES teacher_profiles(teacher_id)
            ON UPDATE CASCADE ON DELETE RESTRICT;
    END IF;

    -- rag_document_chunks -> educational_documents
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_rag_chunks_document') THEN
        ALTER TABLE rag_document_chunks
            ADD CONSTRAINT fk_rag_chunks_document
            FOREIGN KEY (document_id) REFERENCES educational_documents(document_id)
            ON UPDATE CASCADE ON DELETE CASCADE;
    END IF;

    -- academic_evaluations -> module_sections, teacher_profiles
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_academic_eval_section') THEN
        ALTER TABLE academic_evaluations
            ADD CONSTRAINT fk_academic_eval_section
            FOREIGN KEY (section_id) REFERENCES module_sections(section_id)
            ON UPDATE CASCADE ON DELETE RESTRICT;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_academic_eval_teacher') THEN
        ALTER TABLE academic_evaluations
            ADD CONSTRAINT fk_academic_eval_teacher
            FOREIGN KEY (teacher_id) REFERENCES teacher_profiles(teacher_id)
            ON UPDATE CASCADE ON DELETE RESTRICT;
    END IF;

    -- evaluation_results -> academic_evaluations, student_profiles, teacher_profiles
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_eval_results_evaluation') THEN
        ALTER TABLE evaluation_results
            ADD CONSTRAINT fk_eval_results_evaluation
            FOREIGN KEY (evaluation_id) REFERENCES academic_evaluations(evaluation_id)
            ON UPDATE CASCADE ON DELETE CASCADE;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_eval_results_student') THEN
        ALTER TABLE evaluation_results
            ADD CONSTRAINT fk_eval_results_student
            FOREIGN KEY (student_id) REFERENCES student_profiles(student_id)
            ON UPDATE CASCADE ON DELETE CASCADE;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_eval_results_teacher') THEN
        ALTER TABLE evaluation_results
            ADD CONSTRAINT fk_eval_results_teacher
            FOREIGN KEY (teacher_id) REFERENCES teacher_profiles(teacher_id)
            ON UPDATE CASCADE ON DELETE RESTRICT;
    END IF;

    -- student_reading_progress -> student_profiles, educational_documents
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_reading_progress_student') THEN
        ALTER TABLE student_reading_progress
            ADD CONSTRAINT fk_reading_progress_student
            FOREIGN KEY (student_id) REFERENCES student_profiles(student_id)
            ON UPDATE CASCADE ON DELETE CASCADE;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_reading_progress_document') THEN
        ALTER TABLE student_reading_progress
            ADD CONSTRAINT fk_reading_progress_document
            FOREIGN KEY (document_id) REFERENCES educational_documents(document_id)
            ON UPDATE CASCADE ON DELETE CASCADE;
    END IF;

    -- student_module_progress -> student_profiles, modules
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_module_progress_student') THEN
        ALTER TABLE student_module_progress
            ADD CONSTRAINT fk_module_progress_student
            FOREIGN KEY (student_id) REFERENCES student_profiles(student_id)
            ON UPDATE CASCADE ON DELETE CASCADE;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_module_progress_module') THEN
        ALTER TABLE student_module_progress
            ADD CONSTRAINT fk_module_progress_module
            FOREIGN KEY (module_id) REFERENCES modules(module_id)
            ON UPDATE CASCADE ON DELETE CASCADE;
    END IF;

    -- student_activities -> student_profiles, modules, educational_documents
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_activities_student') THEN
        ALTER TABLE student_activities
            ADD CONSTRAINT fk_activities_student
            FOREIGN KEY (student_id) REFERENCES student_profiles(student_id)
            ON UPDATE CASCADE ON DELETE CASCADE;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_activities_module') THEN
        ALTER TABLE student_activities
            ADD CONSTRAINT fk_activities_module
            FOREIGN KEY (module_id) REFERENCES modules(module_id)
            ON UPDATE CASCADE ON DELETE SET NULL;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_activities_document') THEN
        ALTER TABLE student_activities
            ADD CONSTRAINT fk_activities_document
            FOREIGN KEY (document_id) REFERENCES educational_documents(document_id)
            ON UPDATE CASCADE ON DELETE SET NULL;
    END IF;

    -- user_settings -> users
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_user_settings_user') THEN
        ALTER TABLE user_settings
            ADD CONSTRAINT fk_user_settings_user
            FOREIGN KEY (user_id) REFERENCES users(user_id)
            ON UPDATE CASCADE ON DELETE CASCADE;
    END IF;

    -- user_sessions -> users
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_user_sessions_user') THEN
        ALTER TABLE user_sessions
            ADD CONSTRAINT fk_user_sessions_user
            FOREIGN KEY (user_id) REFERENCES users(user_id)
            ON UPDATE CASCADE ON DELETE CASCADE;
    END IF;
END $$;

-- ============================================================================
-- ÍNDICES PARA CONSULTAS FRECUENTES, FILTROS DOCENTES Y BÚSQUEDA RAG
-- ============================================================================
CREATE INDEX IF NOT EXISTS idx_users_role_id
    ON users (role_id);

CREATE INDEX IF NOT EXISTS idx_student_profiles_grade_status
    ON student_profiles (grade, tracking_status);

CREATE INDEX IF NOT EXISTS idx_documents_section_status
    ON educational_documents (section_id, publication_status);

CREATE INDEX IF NOT EXISTS idx_documents_teacher_id
    ON educational_documents (teacher_id);

CREATE INDEX IF NOT EXISTS idx_rag_chunks_document_id
    ON rag_document_chunks (document_id);

CREATE INDEX IF NOT EXISTS idx_rag_chunks_fts
    ON rag_document_chunks USING GIN (search_vector);

CREATE INDEX IF NOT EXISTS idx_academic_eval_section_id
    ON academic_evaluations (section_id);

CREATE INDEX IF NOT EXISTS idx_eval_results_student_id
    ON evaluation_results (student_id, evaluated_at DESC);

CREATE INDEX IF NOT EXISTS idx_eval_results_score
    ON evaluation_results (score);

CREATE INDEX IF NOT EXISTS idx_reading_progress_student_viewed
    ON student_reading_progress (student_id, is_viewed);

CREATE INDEX IF NOT EXISTS idx_student_activities_student_date
    ON student_activities (student_id, occurred_at DESC);

CREATE INDEX IF NOT EXISTS idx_user_sessions_user_active
    ON user_sessions (user_id, expires_at)
    WHERE revoked_at IS NULL;
