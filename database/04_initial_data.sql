-- ============================================================================
-- Panamá Histórica - Fase 3: Datos Iniciales Respaldados por el Código Fuente
-- Archivo: database/04_initial_data.sql
-- Base de datos: panama_historica_db
-- NOTA DE SEGURIDAD: No se almacenan contraseñas reales en este script.
-- Los hashes de acceso deben ser aprovisionados por el backend mediante PBKDF2/bcrypt.
-- ============================================================================

-- 1. Roles (UserRole en lib/models/user_model.dart)
INSERT INTO roles (role_id, code, display_name, description) VALUES
    ('role_student', 'student', 'Estudiante', 'Estudiante de educación media autorizado para consulta de módulos, progreso e Historiador IA.'),
    ('role_teacher', 'teacher', 'Docente', 'Educador institucional autorizado para gestión documental, seguimiento y evaluaciones.')
ON CONFLICT (role_id) DO NOTHING;

-- 2. Permisos RBAC
INSERT INTO permissions (permission_id, code, description) VALUES
    ('perm_view_modules',        'modules:read',         'Visualizar módulos históricos y documentos publicados'),
    ('perm_ask_historian',       'rag:query',            'Realizar consultas documentales al Historiador IA'),
    ('perm_manage_own_progress', 'progress:write_own',   'Registrar avance de lectura propio y página PDF'),
    ('perm_manage_own_settings', 'settings:write_own',   'Actualizar preferencias personales y TTS'),
    ('perm_manage_documents',    'documents:write',      'Cargar, publicar, archivar y eliminar documentos educativos'),
    ('perm_view_students',       'students:read_all',    'Supervisar el seguimiento y avance de estudiantes'),
    ('perm_manage_evaluations',  'evaluations:write',    'Registrar, editar y eliminar calificaciones académicas'),
    ('perm_export_reports',      'reports:export',       'Generar y exportar reportes PDF/CSV')
ON CONFLICT (permission_id) DO NOTHING;

-- 3. Asignación Rol -> Permisos
INSERT INTO role_permissions (role_id, permission_id) VALUES
    ('role_student', 'perm_view_modules'),
    ('role_student', 'perm_ask_historian'),
    ('role_student', 'perm_manage_own_progress'),
    ('role_student', 'perm_manage_own_settings'),
    ('role_teacher', 'perm_view_modules'),
    ('role_teacher', 'perm_ask_historian'),
    ('role_teacher', 'perm_manage_own_settings'),
    ('role_teacher', 'perm_manage_documents'),
    ('role_teacher', 'perm_view_students'),
    ('role_teacher', 'perm_manage_evaluations'),
    ('role_teacher', 'perm_export_reports')
ON CONFLICT (role_id, permission_id) DO NOTHING;

-- 4. Módulo curricular real existente (ModuleModel.getMockModules)
INSERT INTO modules (
    module_id, code, title, description, category,
    estimated_duration, estimated_size, banner_image_path, is_active
) VALUES (
    'mod_contemporanea',
    'MÓDULO 01',
    'Panamá contemporánea',
    'Análisis de la democracia moderna, la gesta patriótica de 1964, el crecimiento urbano y los desafíos históricos del siglo XXI.',
    'Época Contemporánea',
    '4h 00m',
    '36 MB',
    'assets/modules/contemporanea/images/martires-panama.jpg',
    TRUE
) ON CONFLICT (module_id) DO NOTHING;

-- 5. Secciones temáticas del módulo (DocumentStorageService.getSectionsForModule)
INSERT INTO module_sections (section_id, module_id, title, sort_order) VALUES
    ('sec_01',                              'mod_contemporanea', '9 de enero de 1964',                 1),
    ('sec_movimiento_inquilinario_de_1925', 'mod_contemporanea', 'Movimiento Inquilinario de 1925',    2),
    ('sec_tratados_torrijos_carter_1977',   'mod_contemporanea', 'Tratados Torrijos-Carter de 1977',   3),
    ('sec_tratados_torrijos_carter',        'mod_contemporanea', 'Tratados Torrijos-Carter',           4),
    ('sec_otros_acontecimientos',           'mod_contemporanea', 'Otros acontecimientos',              5)
ON CONFLICT (section_id) DO NOTHING;

-- 6. Docentes existentes en AuthService._authorizedTeachers
-- (Sin contraseñas reales; el campo password_hash requiere provisión segura desde backend)
INSERT INTO users (user_id, role_id, full_name, email, password_hash, institution, device_in_use) VALUES
    ('doc_001', 'role_teacher', 'Prof. Alejandro Méndez', 'profesor.historica@meduca.gob.pa', '__PROVISION_VIA_BACKEND__', 'Instituto Nacional de Panamá', 'Dispositivo Docente Autorizado'),
    ('doc_002', 'role_teacher', 'Prof. Carmen Guardia',   'docente@meduca.edu.pa',            '__PROVISION_VIA_BACKEND__', 'Colegio José Antonio Remón Cantera', 'Dispositivo Docente Autorizado'),
    ('doc_003', 'role_teacher', 'Prof. Ricardo Bermúdez', 'profesor@academia.edu.pa',         '__PROVISION_VIA_BACKEND__', 'Academia Panamá', 'Dispositivo Docente Autorizado')
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO teacher_profiles (teacher_id, department, academic_title, is_meduca_verified, verified_at) VALUES
    ('doc_001', 'Departamento de Ciencias Sociales e Historia', 'Catedrático de Historia Republicana', TRUE, CURRENT_TIMESTAMP),
    ('doc_002', 'Departamento de Ciencias Sociales e Historia', 'Catedrático de Historia Republicana', TRUE, CURRENT_TIMESTAMP),
    ('doc_003', 'Departamento de Ciencias Sociales e Historia', 'Catedrático de Historia Republicana', TRUE, CURRENT_TIMESTAMP)
ON CONFLICT (teacher_id) DO NOTHING;

-- 7. Estudiantes existentes en StudentTrackingService._students y AuthService._defaultStudents
INSERT INTO users (user_id, role_id, full_name, email, password_hash, institution, device_in_use) VALUES
    ('usr_001', 'role_student', 'Ricardo Arias',    'r.arias@academia.edu.pa',    '__PROVISION_VIA_BACKEND__', 'Academia Panamá', 'iPhone 13 (Apple Inc.)'),
    ('usr_002', 'role_student', 'Valeria Castillo', 'v.castillo@academia.edu.pa', '__PROVISION_VIA_BACKEND__', 'Academia Panamá', 'Dispositivo Estudiantil'),
    ('usr_003', 'role_student', 'Diego Montero',    'd.montero@academia.edu.pa',  '__PROVISION_VIA_BACKEND__', 'Academia Panamá', 'Dispositivo Estudiantil'),
    ('usr_004', 'role_student', 'Sofía Quintero',   's.quintero@academia.edu.pa', '__PROVISION_VIA_BACKEND__', 'Academia Panamá', 'Dispositivo Estudiantil'),
    ('usr_005', 'role_student', 'Mateo Espino',     'm.espino@academia.edu.pa',   '__PROVISION_VIA_BACKEND__', 'Academia Panamá', 'Dispositivo Estudiantil')
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO student_profiles (
    student_id, grade, section, academic_level, level_title,
    total_study_hours, tracking_status, active_module_id
) VALUES
    ('usr_001', '11° Grado', 'Sección A', 15, 'Historiador Nivel 15', 42.50, 'Activo',   'mod_contemporanea'),
    ('usr_002', '11° Grado', 'Sección A',  1, 'Historiador Nivel 1',  51.00, 'Activo',   'mod_contemporanea'),
    ('usr_003', '10° Grado', 'Sección B',  1, 'Historiador Nivel 1',  22.00, 'Activo',   'mod_contemporanea'),
    ('usr_004', '12° Grado', 'Sección A',  1, 'Historiador Nivel 1',  64.00, 'Activo',   'mod_contemporanea'),
    ('usr_005', '11° Grado', 'Sección B',  1, 'Historiador Nivel 1',  14.50, 'Inactivo', 'mod_contemporanea')
ON CONFLICT (student_id) DO NOTHING;

-- 8. Configuraciones iniciales para los usuarios registrados
INSERT INTO user_settings (user_id)
SELECT user_id FROM users
ON CONFLICT (user_id) DO NOTHING;

-- 9. Documentos iniciales semilla (DocumentStorageService._getInitialSeedDocuments)
-- Se conservan únicamente metadatos y rutas a los assets empaquetados (sin BLOBs).
INSERT INTO educational_documents (
    document_id, section_id, teacher_id, file_name, title, description,
    author, publication_status, file_path, storage_origin, file_type,
    file_size_bytes, is_static_asset, is_indexed, created_at
) VALUES
    (
        'seed_doc_01', 'sec_01', 'doc_001',
        'PDF_9 ENERO 1964_WTRIBALDOS_2023.pdf',
        'El 9 de enero de 1964: lo que no me contaron',
        'Investigación histórica completa y fuentes testimoniales sobre la gesta patriótica de 1964.',
        'Wendy Tribaldos (2.ª edición ampliada, 2023)',
        'published',
        'assets/modules/contemporanea/documents/PDF_9 ENERO 1964_WTRIBALDOS_2023.pdf',
        'app_asset', 'pdf', 24500000, TRUE, TRUE, '2024-01-09T00:00:00Z'
    ),
    (
        'seed_doc_02', 'sec_01', 'doc_001',
        'martires-panama.jpg',
        'Mártires de Panamá - Homenaje a la Soberanía',
        'Fotografía documental del monumento y memoria a los mártires de la gesta del 9 de enero.',
        'Archivo Histórico Nacional',
        'published',
        'assets/modules/contemporanea/images/martires-panama.jpg',
        'app_asset', 'image', 450000, TRUE, TRUE, '2024-01-09T00:00:00Z'
    ),
    (
        'seed_doc_03', 'sec_01', 'doc_001',
        'martires-panama-2.jpg',
        'Mártires de Panamá - Registro Gráfico',
        'Registro histórico fotográfico de las movilizaciones y avenidas limítrofes en 1964.',
        'Patrimonio Histórico de Panamá',
        'published',
        'assets/modules/contemporanea/images/martires-panama-2.jpg',
        'app_asset', 'image', 520000, TRUE, TRUE, '2024-01-09T00:00:00Z'
    ),
    (
        'seed_doc_04', 'sec_01', 'doc_001',
        'martires.jfif',
        'Fotografía Histórica de los Mártires',
        'Retratos e imágenes conmemorativas de los jóvenes patriotas.',
        'Comisión de Monumentos Históricos',
        'published',
        'assets/modules/contemporanea/images/martires.jfif',
        'app_asset', 'image', 380000, TRUE, TRUE, '2024-01-09T00:00:00Z'
    )
ON CONFLICT (document_id) DO NOTHING;

-- 10. Evaluaciones académicas semilla normalizadas (EvaluationStorageService._getInitialSeedEvaluations)
INSERT INTO academic_evaluations (evaluation_id, section_id, teacher_id, activity_title, created_at) VALUES
    ('eval_act_01', 'sec_01',                       'doc_001', 'Comprobación de Lectura: El 9 de enero',          '2024-10-20T00:00:00Z'),
    ('eval_act_02', 'sec_01',                       'doc_001', 'Cuestionario Analítico: Balboa High School',      '2024-10-28T00:00:00Z'),
    ('eval_act_03', 'sec_01',                       'doc_001', 'Ensayo Historiográfico: Los Mártires de Enero',   '2024-10-15T00:00:00Z'),
    ('eval_act_04', 'sec_tratados_torrijos_carter', 'doc_001', 'Análisis de Fuentes Documentales',                '2024-11-02T00:00:00Z'),
    ('eval_act_05', 'sec_tratados_torrijos_carter', 'doc_001', 'Cuestionario Diplomático 1977',                   '2024-11-06T00:00:00Z')
ON CONFLICT (evaluation_id) DO NOTHING;

INSERT INTO evaluation_results (
    result_id, evaluation_id, student_id, teacher_id, score, observations, evaluated_at
) VALUES
    ('seed_eval_01', 'eval_act_01', 'usr_001', 'doc_001',  95.00, 'Excelente análisis crítico del acuerdo Chiari-Kennedy y su relación con la bandera.', '2024-11-04T00:00:00Z'),
    ('seed_eval_02', 'eval_act_02', 'usr_002', 'doc_001',  98.00, 'Dominio perfecto de las fuentes documentales testimoniales de Wendy Tribaldos.', '2024-10-28T00:00:00Z'),
    ('seed_eval_03', 'eval_act_03', 'usr_003', 'doc_001',  82.00, 'Buen trabajo descriptivo. Se sugiere profundizar en las consecuencias de 1977.', '2024-10-15T00:00:00Z'),
    ('seed_eval_04', 'eval_act_04', 'usr_004', 'doc_001', 100.00, 'Desempeño sobresaliente con citas precisas y excelente argumentación historiográfica.', '2024-11-02T00:00:00Z'),
    ('seed_eval_05', 'eval_act_01', 'usr_005', 'doc_001',  64.00, 'Falta lectura comprensiva del material documental. Requiere sesión de refuerzo.', '2024-10-20T00:00:00Z'),
    ('seed_eval_06', 'eval_act_05', 'usr_001', 'doc_001',  90.00, 'Comprensión cabal del proceso de reversión canalera del 31 de diciembre de 1999.', '2024-11-06T00:00:00Z')
ON CONFLICT (result_id) DO NOTHING;

-- 11. Progreso de módulo inicial según StudentTrackingService._students
INSERT INTO student_module_progress (
    module_progress_id, student_id, module_id, completion_ratio, is_offline_downloaded
) VALUES
    ('smp_usr_001_contemp', 'usr_001', 'mod_contemporanea', 0.750, FALSE),
    ('smp_usr_002_contemp', 'usr_002', 'mod_contemporanea', 0.900, FALSE),
    ('smp_usr_003_contemp', 'usr_003', 'mod_contemporanea', 0.400, FALSE),
    ('smp_usr_004_contemp', 'usr_004', 'mod_contemporanea', 0.950, FALSE),
    ('smp_usr_005_contemp', 'usr_005', 'mod_contemporanea', 0.250, FALSE)
ON CONFLICT (module_progress_id) DO NOTHING;
