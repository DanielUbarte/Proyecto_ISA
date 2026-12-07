/// Utilidades de conversión segura para valores devueltos por PostgreSQL.
double parsePgDouble(Object? value, [double fallback = 0.0]) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? fallback;
  return fallback;
}

int parsePgInt(Object? value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

bool parsePgBool(Object? value, [bool fallback = false]) {
  if (value is bool) return value;
  if (value is String) return value.toLowerCase() == 'true' || value == 't';
  return fallback;
}

String parsePgIsoDate(Object? value) {
  if (value is DateTime) return value.toUtc().toIso8601String();
  if (value is String) {
    return DateTime.tryParse(value)?.toUtc().toIso8601String() ??
        DateTime.now().toUtc().toIso8601String();
  }
  return DateTime.now().toUtc().toIso8601String();
}

/// DTO de Usuario alineado con `UserModel` de Flutter y las tablas `users` + perfiles.
class UserDto {
  final String id;
  final String name;
  final String email;
  final String role;
  final String grade;
  final String section;
  final String institution;
  final int level;
  final String levelTitle;
  final String deviceInUse;
  final String avatarUrl;
  final String? department;
  final String? academicTitle;
  final bool isMeducaVerified;

  const UserDto({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.grade,
    required this.section,
    required this.institution,
    required this.level,
    required this.levelTitle,
    required this.deviceInUse,
    required this.avatarUrl,
    this.department,
    this.academicTitle,
    this.isMeducaVerified = false,
  });

  factory UserDto.fromRow(Map<String, dynamic> row) {
    final roleCode = (row['role_code'] as String? ?? 'student').trim();
    final isTeacher = roleCode == 'teacher';
    return UserDto(
      id: row['user_id'] as String,
      name: row['full_name'] as String? ?? '',
      email: row['email'] as String? ?? '',
      role: roleCode,
      grade: isTeacher
          ? (row['department'] as String? ?? 'Departamento de Ciencias Sociales')
          : (row['grade'] as String? ?? '11° Grado'),
      section: row['section'] as String? ?? 'Sección A',
      institution: row['institution'] as String? ?? 'Academia Panamá',
      level: isTeacher ? 30 : parsePgInt(row['academic_level'], 1),
      levelTitle: isTeacher
          ? (row['academic_title'] as String? ?? 'Docente Autorizado')
          : (row['level_title'] as String? ?? 'Historiador Inicial Nivel 1'),
      deviceInUse: row['device_in_use'] as String? ?? '',
      avatarUrl: row['avatar_url'] as String? ?? '',
      department: row['department'] as String?,
      academicTitle: row['academic_title'] as String?,
      isMeducaVerified: parsePgBool(row['is_meduca_verified']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'grade': grade,
        'section': section,
        'institution': institution,
        'level': level,
        'levelTitle': levelTitle,
        'deviceInUse': deviceInUse,
        'avatarUrl': avatarUrl,
        if (department != null) 'department': department,
        if (academicTitle != null) 'academicTitle': academicTitle,
        if (role == 'teacher') 'isMeducaVerified': isMeducaVerified,
      };
}

/// DTO de Documento Educativo alineado con `EducationalDocumentModel`.
class DocumentDto {
  final String id;
  final String fileName;
  final String title;
  final String description;
  final String author;
  final String createdAt;
  final String teacherId;
  final String teacherName;
  final String moduleId;
  final String moduleTitle;
  final String sectionId;
  final String sectionTitle;
  final String status;
  final String filePath;
  final String storageOrigin;
  final String fileType;
  final int fileSizeBytes;
  final bool isStaticAsset;
  final bool isIndexed;

  const DocumentDto({
    required this.id,
    required this.fileName,
    required this.title,
    required this.description,
    required this.author,
    required this.createdAt,
    required this.teacherId,
    required this.teacherName,
    required this.moduleId,
    required this.moduleTitle,
    required this.sectionId,
    required this.sectionTitle,
    required this.status,
    required this.filePath,
    required this.storageOrigin,
    required this.fileType,
    required this.fileSizeBytes,
    required this.isStaticAsset,
    required this.isIndexed,
  });

  factory DocumentDto.fromRow(Map<String, dynamic> row) {
    return DocumentDto(
      id: row['document_id'] as String,
      fileName: row['file_name'] as String? ?? '',
      title: row['title'] as String? ?? '',
      description: row['description'] as String? ?? '',
      author: row['author'] as String? ?? '',
      createdAt: parsePgIsoDate(row['created_at']),
      teacherId: row['teacher_id'] as String? ?? '',
      teacherName: row['teacher_name'] as String? ?? 'Docente Autorizado',
      moduleId: row['module_id'] as String? ?? 'mod_contemporanea',
      moduleTitle: row['module_title'] as String? ?? 'Panamá Contemporánea',
      sectionId: row['section_id'] as String? ?? 'sec_01',
      sectionTitle: row['section_title'] as String? ?? '9 de enero de 1964',
      status: row['publication_status'] as String? ?? 'draft',
      filePath: row['file_path'] as String? ?? '',
      storageOrigin: row['storage_origin'] as String? ?? 'app_asset',
      fileType: row['file_type'] as String? ?? 'pdf',
      fileSizeBytes: parsePgInt(row['file_size_bytes']),
      isStaticAsset: parsePgBool(row['is_static_asset']),
      isIndexed: parsePgBool(row['is_indexed']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fileName': fileName,
        'title': title,
        'description': description,
        'author': author,
        'createdAt': createdAt,
        'teacherId': teacherId,
        'teacherName': teacherName,
        'moduleId': moduleId,
        'moduleTitle': moduleTitle,
        'sectionId': sectionId,
        'sectionTitle': sectionTitle,
        'status': status,
        'filePath': filePath,
        'storageOrigin': storageOrigin,
        'fileType': fileType,
        'fileSizeBytes': fileSizeBytes,
        'isStaticAsset': isStaticAsset,
        'isIndexed': isIndexed,
      };
}

/// DTO de Resultado de Evaluación alineado con `AcademicEvaluationModel`.
class EvaluationResultDto {
  final String id;
  final String evaluationId;
  final String studentId;
  final String studentName;
  final String studentGrade;
  final String teacherId;
  final String teacherName;
  final String moduleId;
  final String moduleTitle;
  final String sectionId;
  final String sectionTitle;
  final String activityTitle;
  final double score;
  final String observations;
  final String createdAt;

  const EvaluationResultDto({
    required this.id,
    required this.evaluationId,
    required this.studentId,
    required this.studentName,
    required this.studentGrade,
    required this.teacherId,
    required this.teacherName,
    required this.moduleId,
    required this.moduleTitle,
    required this.sectionId,
    required this.sectionTitle,
    required this.activityTitle,
    required this.score,
    required this.observations,
    required this.createdAt,
  });

  factory EvaluationResultDto.fromRow(Map<String, dynamic> row) {
    return EvaluationResultDto(
      id: row['result_id'] as String,
      evaluationId: row['evaluation_id'] as String,
      studentId: row['student_id'] as String,
      studentName: row['student_name'] as String? ?? 'Estudiante',
      studentGrade: row['student_grade'] as String? ?? '11° Grado',
      teacherId: row['teacher_id'] as String,
      teacherName: row['teacher_name'] as String? ?? 'Docente Autorizado',
      moduleId: row['module_id'] as String? ?? 'mod_contemporanea',
      moduleTitle: row['module_title'] as String? ?? 'Panamá Contemporánea',
      sectionId: row['section_id'] as String? ?? 'sec_01',
      sectionTitle: row['section_title'] as String? ?? 'General',
      activityTitle: row['activity_title'] as String? ?? 'Comprobación',
      score: parsePgDouble(row['score']),
      observations: row['observations'] as String? ?? '',
      createdAt: parsePgIsoDate(row['evaluated_at']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'evaluationId': evaluationId,
        'studentId': studentId,
        'studentName': studentName,
        'studentGrade': studentGrade,
        'teacherId': teacherId,
        'teacherName': teacherName,
        'moduleId': moduleId,
        'moduleTitle': moduleTitle,
        'sectionId': sectionId,
        'sectionTitle': sectionTitle,
        'activityTitle': activityTitle,
        'score': score,
        'observations': observations,
        'createdAt': createdAt,
      };
}
