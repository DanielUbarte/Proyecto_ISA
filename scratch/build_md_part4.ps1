# build_md_part4.ps1
# Secciones 20 a 24 (Casos de Uso, Arquitectura de Análisis, Base de Datos, Trazabilidad y Fichas)
$ErrorActionPreference = "Stop"
$mdPath = "c:\Users\Daniel Ubarte\Documents\Proyecto_ISA\docs\DOCUMENTO_VISION_REQUERIMIENTOS_ARQUITECTURA_PANAMA_HISTORICA.md"

$p4 = @"

---

# 20. Modelo de Casos de Uso

### 20.1. Definición de Actores
En conformidad estricta con los estándares de ingeniería de software y el código fuente (`UserRole`), los actores del sistema son entidades externas reales:
1. **Estudiante:** Actor humano primario que accede a las lecturas históricas, visualiza documentos PDF, reproduce audio TTS, consulta al Historiador IA y monitorea su avance.
2. **Docente:** Actor humano primario que administra la biblioteca documental, registra y edita calificaciones, evalúa las analíticas de desempeño y genera reportes oficiales.

*(Nota metodológica: El rol Administrador y el Sistema Local se excluyen de la diagramación de casos de uso por no constituir actores externos implementados en la aplicación móvil actual)*.

### 20.2. Diagrama de Actores

```mermaid
flowchart LR
    subgraph Actores Externos del Sistema
        E["fa:fa-user-graduate Estudiante\n(Actor Primario)"]
        D["fa:fa-chalkboard-teacher Docente\n(Actor Primario)"]
    end
    
    subgraph Límite del Sistema: Panamá Histórica
        APP["Aplicación Móvil Panamá Histórica\n(Ecosistema Flutter / Dart)"]
    end
    
    E -->|Interactúa con lecturas, IA y progreso| APP
    D -->|Gestiona documentos, notas y reportes| APP
```

### 20.2.1. Catálogo e Identificación de Casos de Uso

| ID Caso de Uso | Nombre del Caso de Uso | Actor Principal | Módulo del Sistema |
| :---: | :--- | :---: | :--- |
| **CU-01** | Iniciar Sesión en la Aplicación | Estudiante / Docente | Autenticación |
| **CU-02** | Registrar Nuevo Perfil de Estudiante | Estudiante | Autenticación |
| **CU-03** | Visualizar Dashboard Personal | Estudiante | Home / Navegación |
| **CU-04** | Explorar Contenido Histórico (1964) | Estudiante | Contenido Histórico |
| **CU-05** | Visualizar Documento Histórico en PDF | Estudiante | Lector Documental |
| **CU-06** | Visualizar Fotografías Testimoniales | Estudiante | Galería Multimedia |
| **CU-07** | Reproducir Narración de Contenido (TTS) | Estudiante | Accesibilidad |
| **CU-08** | Consultar al Historiador IA (RAG) | Estudiante | Historiador IA |
| **CU-09** | Consultar Dashboard Administrativo Docente | Docente | Panel Docente |
| **CU-10** | Cargar e Indexar Documento Educativo PDF | Docente | Gestión Documental |
| **CU-11** | Registrar y Modificar Calificaciones | Docente | Evaluaciones |
| **CU-12** | Consultar Analíticas de Rendimiento Grupal | Docente | Evaluaciones |
| **CU-13** | Exportar Reporte Académico Oficial (PDF / CSV) | Docente | Reportes |
| **CU-14** | Cerrar Sesión Activa | Estudiante / Docente | Perfil y Ajustes |

### 20.2.3. Diagrama General de Casos de Uso

```mermaid
flowchart TD
    subgraph Actores
        Estudiante["Estudiante"]
        Docente["Docente"]
    end

    subgraph Casos de Uso: Estudiante
        CU01["CU-01: Iniciar Sesión"]
        CU02["CU-02: Registrar Perfil"]
        CU03["CU-03: Visualizar Dashboard"]
        CU04["CU-04: Explorar Contenido 1964"]
        CU05["CU-05: Leer Documento PDF"]
        CU06["CU-06: Ver Fotografías"]
        CU07["CU-07: Escuchar Narración TTS"]
        CU08["CU-08: Consultar Historiador IA"]
    end

    subgraph Casos de Uso: Docente
        CU09["CU-09: Dashboard Docente"]
        CU10["CU-10: Cargar Documento PDF"]
        CU11["CU-11: Registrar Calificaciones"]
        CU12["CU-12: Ver Analíticas de Grupo"]
        CU13["CU-13: Exportar Reportes (PDF/CSV)"]
        CU14["CU-14: Cerrar Sesión"]
    end

    Estudiante --> CU01
    Estudiante --> CU02
    Estudiante --> CU03
    Estudiante --> CU04
    Estudiante --> CU05
    Estudiante --> CU06
    Estudiante --> CU07
    Estudiante --> CU08
    Estudiante --> CU14

    Docente --> CU01
    Docente --> CU09
    Docente --> CU10
    Docente --> CU11
    Docente --> CU12
    Docente --> CU13
    Docente --> CU14

    CU08 -.->|<<include>>| CU05
    CU13 -.->|<<include>>| CU12
```

---

# 21. Modelo de Arquitectura de Análisis

### 21.1. Diagrama de Arquitectura de Análisis (Frontera - Control - Entidad / BCE)

```mermaid
flowchart TD
    subgraph Fronteras (Boundary - UI)
        B_Login["LoginScreen / TeacherLoginScreen"]
        B_Home["HomeScreen / TeacherDashboardScreen"]
        B_Content["ContemporaneaContent / PdfViewerWidget"]
        B_Historian["HistorianScreen"]
        B_Evaluations["TeacherEvaluationsScreen / RegisterScreen"]
    end

    subgraph Controles (Control - Services)
        C_Auth["AuthService"]
        C_Content["ContentService"]
        C_AI["AIService / RetrievalEngine"]
        C_TTS["TTSService"]
        C_Doc["DocumentStorageService / IndexerService"]
        C_Eval["EvaluationStorageService"]
        C_Export["ReportExportService"]
    end

    subgraph Entidades (Entity - Domain Models)
        E_User["UserModel"]
        E_Doc["EducationalDocumentModel"]
        E_Chunk["DocumentChunk"]
        E_Msg["ChatMessageModel"]
        E_Eval["AcademicEvaluationModel"]
        E_Track["StudentTrackingModel"]
    end

    B_Login --> C_Auth
    C_Auth --> E_User

    B_Content --> C_Content
    B_Content --> C_TTS

    B_Historian --> C_AI
    C_AI --> E_Chunk
    C_AI --> E_Msg

    B_Evaluations --> C_Eval
    B_Evaluations --> C_Export
    C_Eval --> E_Eval
    C_Eval --> E_Track
    C_Doc --> E_Doc
    C_Doc --> E_Chunk
```

### 21.2. Clases de Análisis Identificadas
* **Clases Frontera (Boundary):** Vistas y pantallas que interactúan con el usuario (`LoginScreen`, `HomeScreen`, `ContemporaneaContent`, `HistorianScreen`, `TeacherEvaluationsScreen`, `TeacherAddDocumentScreen`).
* **Clases Control:** Controladores de lógica de negocio y mediadores de persistencia (`AuthService`, `AIService`, `RetrievalEngine`, `EvaluationStorageService`, `DocumentStorageService`, `ReportExportService`, `TTSService`).
* **Clases Entidad:** Objetos de dominio que encapsulan el estado de negocio (`UserModel`, `EducationalDocumentModel`, `AcademicEvaluationModel`, `DocumentChunk`, `ChatMessageModel`, `StudentTrackingModel`).

### 21.3. Diagramas de Interacción de Análisis

#### 21.3.1. Diagrama de Secuencia 1: Consulta al Historiador IA (Flujo RAG Local)

```mermaid
sequenceDiagram
    autonumber
    actor Estudiante
    participant B_Hist as HistorianScreen (Frontera)
    participant C_AI as AIService (Control)
    participant C_Ret as RetrievalEngine (Control)
    participant C_Gen as RAGResponseGenerator (Control)
    participant E_Chunks as DocumentChunk (Entidad)

    Estudiante->>B_Hist: Ingresa pregunta ("¿Qué ocurrió el 9 de enero?")
    B_Hist->>C_AI: askHistorian(pregunta)
    C_AI->>C_Ret: retrieve(pregunta)
    C_Ret->>E_Chunks: Extrae tokens y computa BM25
    E_Chunks-->>C_Ret: Puntuaciones de similitud
    
    alt Score < 3.2 o Coverage < 0.35
        C_Ret-->>C_AI: RetrievalResult.insufficient()
        C_AI-->>B_Hist: ChatMessageModel(abstención documental)
        B_Hist-->>Estudiante: Muestra mensaje de falta de evidencia
    else Evidencia Suficiente (Score >= 3.2)
        C_Ret-->>C_AI: RetrievalResult(chunks recuperados)
        C_AI->>C_Gen: generate(pregunta, chunks)
        C_Gen-->>C_AI: RAGResponse(síntesis + citas de fuentes)
        C_AI-->>B_Hist: ChatMessageModel(respuesta estructurada)
        B_Hist-->>Estudiante: Despliega respuesta pedagógica con referencias
    end
```

#### 21.3.2. Diagrama de Secuencia 2: Registro y Exportación de Calificaciones

```mermaid
sequenceDiagram
    autonumber
    actor Docente
    participant B_Eval as TeacherEvaluationsScreen (Frontera)
    participant B_Reg as EvaluationRegisterScreen (Frontera)
    participant C_Store as EvaluationStorageService (Control)
    participant C_Exp as ReportExportService (Control)
    participant E_Eval as AcademicEvaluationModel (Entidad)

    Docente->>B_Eval: Pulsa "Registrar Calificación"
    B_Eval->>B_Reg: Abre formulario modal
    Docente->>B_Reg: Ingresa estudiante, módulo, nota (85.5) y observaciones
    B_Reg->>C_Store: saveEvaluation(evaluación)
    C_Store->>E_Eval: Instancia modelo y computa nivel "Bueno"
    C_Store->>C_Store: Persiste en SharedPreferences (academic_evaluations_v1)
    C_Store-->>B_Reg: Confirmación de guardado
    B_Reg-->>B_Eval: Retorna true y recarga listado
    Docente->>B_Eval: Pulsa "Exportar a PDF"
    B_Eval->>C_Exp: generatePdfReport(datos)
    C_Exp-->>B_Eval: Archivo PDF generado en almacenamiento local
    B_Eval-->>Docente: Muestra diálogo de éxito y ruta del archivo
```

---

# 22. Modelo de Base de Datos

### 22.1. Modelo Conceptual (Diagrama Entidad-Relación Propuesto)

```mermaid
erDiagram
    USUARIO ||--o{ EVALUACION : "es calificado"
    USUARIO ||--o{ PROGRESO_MODULO : "registra"
    USUARIO }|--|| ROL : "pertenece a"
    DOCENTE_INFO ||--|| USUARIO : "extiende perfil"
    DOCENTE_INFO ||--o{ DOCUMENTO : "publica"
    DOCENTE_INFO ||--o{ EVALUACION : "evalúa"
    MODULO ||--o{ SECCION : "contiene"
    MODULO ||--o{ EVALUACION : "evalúa contenido de"
    SECCION ||--o{ DOCUMENTO : "asocia"
    DOCUMENTO ||--o{ FRAGMENTO_RAG : "se divide en"
    
    USUARIO {
        string id PK
        string nombre
        string correo UK
        string grado
        string institucion
        datetime fecha_registro
    }

    ROL {
        int id PK
        string nombre_rol
        string descripcion
    }

    DOCUMENTO {
        string id PK
        string titulo
        string categoria
        string ruta_archivo
        int anio
        boolean es_base
        datetime creado_en
    }

    FRAGMENTO_RAG {
        string id PK
        string documento_id FK
        int pagina
        string seccion
        text contenido_texto
    }

    EVALUACION {
        string id PK
        string estudiante_id FK
        string docente_id FK
        string modulo_id FK
        string actividad
        float calificacion
        string nivel_desempeno
        text observaciones
        datetime fecha_evaluacion
    }

    PROGRESO_MODULO {
        string id PK
        string usuario_id FK
        string modulo_id FK
        float porcentaje_completado
        int ultima_pagina_pdf
        datetime ultima_actividad
    }
```

### 22.2. Modelo Lógico Relacional (Esquema en 3FN)
* **ROLES** (`id_rol` [PK], `nombre_rol` [UK], `descripcion`).
* **USUARIOS** (`id_usuario` [PK], `nombre_completo`, `correo_electronico` [UK], `id_rol` [FK $\rightarrow$ ROLES.id_rol], `grado_academico`, `institucion_educativa`, `fecha_creacion`).
* **MODULOS_HISTORICOS** (`id_modulo` [PK], `codigo_modulo` [UK], `titulo_modulo`, `periodo_historico`, `descripcion_curricular`).
* **DOCUMENTOS_EDUCATIVOS** (`id_documento` [PK], `id_docente_propietario` [FK $\rightarrow$ USUARIOS.id_usuario], `titulo_documento`, `categoria`, `ruta_almacenamiento_local`, `anio_historico`, `es_documento_base`, `fecha_publicacion`).
* **FRAGMENTOS_RAG** (`id_fragmento` [PK], `id_documento` [FK $\rightarrow$ DOCUMENTOS_EDUCATIVOS.id_documento], `numero_pagina`, `identificador_seccion`, `texto_fragmento`).
* **EVALUACIONES_ACADEMICAS** (`id_evaluacion` [PK], `id_estudiante` [FK $\rightarrow$ USUARIOS.id_usuario], `id_docente` [FK $\rightarrow$ USUARIOS.id_usuario], `id_modulo` [FK $\rightarrow$ MODULOS_HISTORICOS.id_modulo], `nombre_actividad`, `puntaje_numerico`, `nivel_desempeno`, `observaciones_pedagogicas`, `fecha_registro`).
* **PROGRESO_ESTUDIANTIL** (`id_progreso` [PK], `id_estudiante` [FK $\rightarrow$ USUARIOS.id_usuario], `id_modulo` [FK $\rightarrow$ MODULOS_HISTORICOS.id_modulo], `porcentaje_lectura`, `ultima_pagina_leida`, `fecha_actualizacion`).

### 22.3. Modelo Físico SQL Propuesto (DDL Estándar)

```sql
-- DDL Propuesto para Migración a Base de Datos Relacional (PostgreSQL / SQLite)
CREATE TABLE roles (
    id_rol SERIAL PRIMARY KEY,
    nombre_rol VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE usuarios (
    id_usuario VARCHAR(36) PRIMARY KEY,
    nombre_completo VARCHAR(120) NOT NULL,
    correo_electronico VARCHAR(100) NOT NULL UNIQUE,
    id_rol INT NOT NULL REFERENCES roles(id_rol),
    grado_academico VARCHAR(20) NOT NULL DEFAULT '11° Grado',
    institucion_educativa VARCHAR(150) NOT NULL,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE documentos_educativos (
    id_documento VARCHAR(36) PRIMARY KEY,
    id_docente VARCHAR(36) REFERENCES usuarios(id_usuario),
    titulo_documento VARCHAR(200) NOT NULL,
    categoria VARCHAR(50) NOT NULL,
    ruta_archivo VARCHAR(255) NOT NULL,
    anio_historico INT,
    es_documento_base BOOLEAN DEFAULT FALSE,
    fecha_publicacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE fragmentos_rag (
    id_fragmento VARCHAR(50) PRIMARY KEY,
    id_documento VARCHAR(36) NOT NULL REFERENCES documentos_educativos(id_documento) ON DELETE CASCADE,
    numero_pagina INT NOT NULL,
    seccion VARCHAR(100),
    texto_fragmento TEXT NOT NULL
);

CREATE TABLE evaluaciones_academicas (
    id_evaluacion VARCHAR(36) PRIMARY KEY,
    id_estudiante VARCHAR(36) NOT NULL REFERENCES usuarios(id_usuario),
    id_docente VARCHAR(36) NOT NULL REFERENCES usuarios(id_usuario),
    nombre_actividad VARCHAR(150) NOT NULL,
    puntaje_numerico NUMERIC(5,2) NOT NULL CHECK (puntaje_numerico >= 0.0 AND puntaje_numerico <= 100.0),
    nivel_desempeno VARCHAR(30) NOT NULL,
    observaciones_pedagogicas TEXT,
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### 22.4. Comparativa Técnica: Persistencia Actual vs. Modelo Relacional Propuesto

| Criterio de Comparación | Implementación Actual (SharedPreferences + JSON) | Modelo Relacional Propuesto (SQL) |
| :--- | :--- | :--- |
| **Mecanismo de Almacenamiento** | Archivos XML de clave-valor nativos de Android y archivo JSON estático en assets. | Motor de base de datos relacional (SQLite local / PostgreSQL en servidor). |
| **Integridad Referencial** | Nula. La relación entre evaluaciones y estudiantes se maneja manualmente por strings en memoria. | Forzada por claves foráneas (`FOREIGN KEY`) con borrado y actualización en cascada. |
| **Transaccionalidad (ACID)** | No soportada. Si falla la escritura en disco, se produce corrupción o desincronización (Fallo prueba 15). | Soportada mediante transacciones atómicas (`BEGIN TRANSACTION ... COMMIT / ROLLBACK`). |
| **Concurrencia** | Vulnerable a sobrescritura asíncrona (*Lost Update*) ante respuestas fuera de orden (Fallo prueba 13). | Controlada mediante bloqueo a nivel de fila y control de concurrencia optimista (`version_id`). |
| **Persistencia de Fragmentos RAG** | Solo fragmentos estáticos en assets. Los fragmentos dinámicos en RAM se pierden al reiniciar. | Persistente. Todos los fragmentos extraídos de nuevos PDFs se almacenan en la tabla `fragmentos_rag`. |

---

# 23. Correspondencia de Necesidades de Actores y Casos de Uso

### 23.1. Matriz de Trazabilidad Integral

| Necesidad del Actor | ID Requerimiento Funcional | ID Requerimiento No Funcional | ID Caso de Uso | Módulo / Archivo Dart en el Código |
| :--- | :---: | :---: | :---: | :--- |
| Ingresar de forma diferenciada según rol | **RF-AUT-001** | RNF-002, RNF-006 | **CU-01** | [lib/services/auth_service.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/auth_service.dart) |
| Consultar hechos cronológicos del 9 de enero | **RF-HIS-001** | RNF-003, RNF-005 | **CU-04** | [lib/modules/contemporanea/contemporanea_content.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/modules/contemporanea/contemporanea_content.dart) |
| Leer documentos históricos en formato PDF | **RF-HIS-002** | RNF-005, RNF-010 | **CU-05** | [lib/modules/contemporanea/widgets/pdf_viewer_widget.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/modules/contemporanea/widgets/pdf_viewer_widget.dart) |
| Escuchar la narración auditiva del contenido | **RF-TTS-001** | RNF-004, RNF-005 | **CU-07** | [lib/services/tts_service.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/tts_service.dart) |
| Resolver dudas históricas con citas exactas | **RF-IA-001**, **RF-IA-004** | RNF-001, RNF-009 | **CU-08** | [lib/services/ai_service.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/ai_service.dart) y [retrieval_engine.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/rag/retrieval_engine.dart) |
| Cargar nuevos PDFs para enriquecer el curso | **RF-DOC-001** | RNF-006, RNF-010 | **CU-10** | [lib/screens/teacher/teacher_add_document_screen.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/screens/teacher/teacher_add_document_screen.dart) |
| Registrar y modificar calificaciones de alumnos | **RF-EVA-001** | RNF-002, RNF-008 | **CU-11** | [lib/screens/teacher/evaluation_register_screen.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/screens/teacher/evaluation_register_screen.dart) |
| Identificar alumnos en riesgo pedagógico | **RF-EVA-002** | RNF-003, RNF-006 | **CU-12** | [lib/services/evaluation_storage_service.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/evaluation_storage_service.dart) |
| Exportar actas oficiales a PDF y hojas de cálculo | **RF-REP-001**, **RF-REP-002** | RNF-002, RNF-007 | **CU-13** | [lib/services/report_export_service.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/report_export_service.dart) |

---

# 24. Actores y sus Responsabilidades

### 24.1. Cuadros de Casos de Uso (Fichas Descriptivas Centrales)

#### Ficha de Caso de Uso: CU-08 – Consultar al Historiador IA (RAG)
* **Nombre:** Consultar al Historiador IA.
* **Actor Principal:** Estudiante.
* **Objetivo:** Obtener una respuesta pedagógica estructurada y sustentada en fuentes historiográficas oficiales panameñas a partir de una duda sobre el 9 de enero de 1964.
* **Precondiciones:**
  1. El estudiante ha iniciado sesión con su cuenta activa.
  2. El archivo base de fragmentos documentales `indexed_chunks.json` se encuentra disponible en memoria.
* **Flujo Principal:**
  1. El estudiante accede a la pantalla del Historiador IA desde la barra de navegación o botón flotante.
  2. El sistema despliega el historial previo del chat y el banner informativo sobre fuentes exclusivas.
  3. El estudiante redacta su consulta en el campo de texto y pulsa el botón de envío.
  4. El sistema agrega inmediatamente el mensaje del usuario a la lista visual e invoca `AIService.askHistorian()`.
  5. `RetrievalEngine` ejecuta la búsqueda BM25 sobre los fragmentos indexados.
  6. El sistema comprueba que el mejor fragmento supere los umbrales de evidencia ($Score \ge 3.2$ y $Coverage \ge 0.35$).
  7. `RAGResponseGenerator` compone la respuesta textual pedagógica incorporando las citas documentales (título, sección y página).
  8. La interfaz presenta la tarjeta de respuesta del Historiador IA con las fuentes referenciadas.
* **Flujos Alternativos:**
  * *4a. Sugerencia rápida:* El estudiante pulsa uno de los temas sugeridos en chips (ej. *"¿Qué ocurrió el 9 de enero?"*). El sistema ejecuta el flujo desde el paso 4.
  * *6a. Disponibilidad de Gemini API:* Si se suministró `GEMINI_API_KEY` en tiempo de compilación y hay conexión a Internet, el sistema envía los fragmentos a la API de Gemini para estilizar la respuesta antes de presentarla.
* **Excepciones:**
  * *6b. Falta de evidencia documental (Abstención):* Si la puntuación máxima es menor a 3.2 o el ratio de cobertura es menor a 0.35, el sistema retorna el mensaje de abstención formal: *"No encuentro información suficiente en los documentos históricos autorizados para responder con certeza a su consulta"*.
  * *6c. Falla de red en API externa:* Si la llamada a Gemini excede el timeout (10s) o falla la conexión, el bloque `catch (_)` conmuta inmediatamente al generador local determinista sin mostrar error al estudiante.
* **Postcondiciones:** El mensaje del usuario y la respuesta del asistente quedan registrados en la sesión activa del chat.

---

#### Ficha de Caso de Uso: CU-11 – Registrar y Modificar Calificaciones
* **Nombre:** Registrar y Modificar Calificaciones de Estudiantes.
* **Actor Principal:** Docente.
* **Objetivo:** Asentar una calificación numérica de 0.0 a 100.0 puntos a un estudiante evaluado, computar su nivel de logro pedagógico y actualizar el historial en almacenamiento local.
* **Precondiciones:**
  1. El usuario está autenticado con rol `teacher`.
  2. Existen estudiantes disponibles en el directorio del docente.
* **Flujo Principal:**
  1. El docente accede a la pantalla de Evaluaciones y pulsa *"Registrar Calificación"*.
  2. El sistema despliega el formulario modal `EvaluationRegisterScreen`.
  3. El docente selecciona el estudiante, el módulo histórico, la sección temática e ingresa el título de la actividad.
  4. El docente digita la calificación numérica (ej. 88.0 pts) y redacta observaciones formativas.
  5. El sistema valida en tiempo real que la nota esté en el rango 0.0 a 100.0 y computa el nivel cualitativo (ej. "Bueno").
  6. El docente pulsa *"Guardar Calificación"*.
  7. `EvaluationStorageService` actualiza la colección en memoria y persiste el registro en `academic_evaluations_v1` de `SharedPreferences`.
  8. El sistema muestra un mensaje de confirmación y actualiza la lista del historial y las analíticas grupales.
* **Flujos Alternativos:**
  * *3a. Modificación de evaluación existente:* El docente selecciona una tarjeta previa y pulsa *"Editar"*. El formulario precarga los datos y actualiza el registro existente en lugar de crear uno nuevo.
* **Excepciones:**
  * *5a. Nota fuera de rango:* Si el docente ingresa un valor menor a 0 o mayor a 100, la interfaz bloquea el botón de guardado y muestra un error de validación bajo el campo numérico.
  * *7a. Falla de persistencia:* Si el guardado en disco arroja error, se notifica al docente mediante SnackBar de error.
* **Postcondiciones:** La calificación queda guardada de forma no volátil y los promedios grupales se recalculan automáticamente.

---

#### Ficha de Caso de Uso: CU-13 – Exportar Reporte Académico Oficial
* **Nombre:** Exportar Reporte Académico Oficial a PDF y CSV.
* **Actor Principal:** Docente.
* **Objetivo:** Generar archivos físicos estructurados en formatos PDF formal y hoja de cálculo CSV con los registros de notas y estadísticas del grupo.
* **Precondiciones:**
  1. El docente ha iniciado sesión institucional.
  2. Existen evaluaciones registradas para el criterio de filtrado activo.
* **Flujo Principal:**
  1. El docente accede a la pestaña *"Reportes y Analíticas"* en `TeacherEvaluationsScreen`.
  2. El sistema muestra los indicadores consolidados: promedio general, tasa de aprobación y estudiantes en rezago.
  3. El docente selecciona el formato deseado (*"Exportar a PDF"* o *"Exportar a Excel (CSV)"*).
  4. `ReportExportService` genera el archivo físico correspondiente en el directorio de documentos de la app.
  5. El sistema presenta un diálogo de confirmación que detalla la cantidad de registros incluidos, el promedio calculado y la ruta local del archivo generado.
* **Flujos Alternativos:**
  * *1a. Filtrado previo:* El docente aplica filtros por rango de fecha, módulo o nivel de rendimiento antes del paso 3; el reporte generado incluye únicamente los registros filtrados.
* **Excepciones:**
  * *2a. Sin registros para exportar:* Si no hay evaluaciones que coincidan con el filtro, el sistema deshabilita las opciones de exportación y notifica al docente.
* **Postcondiciones:** El archivo generado (.pdf o .csv) queda disponible en el almacenamiento del dispositivo para ser compartido por correo institucional o mensajería oficial.

"@

[System.IO.File]::AppendAllText($mdPath, $p4, [System.Text.Encoding]::UTF8)
Write-Host "Parte 4 completada exitosamente."
