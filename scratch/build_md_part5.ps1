# build_md_part5.ps1
# Secciones 25 a 29, Glosario y Anexo Técnico
$ErrorActionPreference = "Stop"
$mdPath = "c:\Users\Daniel Ubarte\Documents\Proyecto_ISA\docs\DOCUMENTO_VISION_REQUERIMIENTOS_ARQUITECTURA_PANAMA_HISTORICA.md"

$p5 = @"

---

# 25. Modelo de Análisis

### 25.1. Diagrama de Clases (Modelo de Objetos de Dominio)

```mermaid
classDiagram
    class UserModel {
        +String id
        +String name
        +String email
        +String grade
        +String institution
        +UserRole role
        +bool isTeacher
        +bool isStudent
        +UserModel copyWith()
        +Map toJson()
    }

    class EducationalDocumentModel {
        +String id
        +String title
        +String description
        +String category
        +String section
        +int year
        +String assetPath
        +bool isBaseDocument
        +String teacherId
        +String teacherName
        +DateTime createdAt
        +String formattedDate
        +Map toJson()
    }

    class DocumentChunk {
        +String id
        +String docId
        +String documentTitle
        +String section
        +int page
        +String text
        +List~String~ keywords
        +Map toJson()
    }

    class AcademicEvaluationModel {
        +String id
        +String studentId
        +String studentName
        +String studentGrade
        +String moduleId
        +String moduleTitle
        +String sectionTitle
        +String activityTitle
        +double score
        +String performanceLevel
        +String observations
        +String teacherId
        +String teacherName
        +DateTime createdAt
        +bool isApproved
        +String formattedDate
        +Map toJson()
    }

    class StudentTrackingModel {
        +String id
        +String name
        +String email
        +String grade
        +String section
        +double progress
        +String studyHours
        +String lastActive
        +String status
        +String activeModule
        +int documentsRead
        +List~String~ completedModules
        +List~String~ pendingModules
        +Map~String, double~ moduleProgress
    }

    class ChatMessageModel {
        +String id
        +String sender
        +String message
        +String timestamp
        +String cardTitle
        +List~String~ tags
        +List~RAGReference~ sources
        +bool isAbstention
        +bool isUser
    }

    class RAGReference {
        +String documentTitle
        +String section
        +int page
        +String excerpt
    }

    UserModel "1" --> "*" AcademicEvaluationModel : es evaluado en
    EducationalDocumentModel "1" *-- "*" DocumentChunk : se segmenta en
    AcademicEvaluationModel "*" --> "1" UserModel : califica a
    ChatMessageModel "1" o-- "*" RAGReference : cita como evidencia
```

### 25.2. Identificación de Clases (Entidad, Frontera y Control)

| Tipo de Clase | Nombre de la Clase en Código | Responsabilidad Arquitectónica Principal |
| :--- | :--- | :--- |
| **Entidad (Entity)** | `UserModel` | Representa la identidad, credenciales y rol del usuario (`student` o `teacher`). |
| **Entidad (Entity)** | `EducationalDocumentModel` | Modela los metadatos y ubicación física de documentos PDF educativos. |
| **Entidad (Entity)** | `DocumentChunk` | Modela la unidad mínima de texto indexado para recuperación semántica RAG. |
| **Entidad (Entity)** | `AcademicEvaluationModel` | Modela una evaluación académica formal, puntaje y nivel de desempeño. |
| **Entidad (Entity)** | `StudentTrackingModel` | Modela el expediente estudiantil, horas de estudio y progreso curricular. |
| **Entidad (Entity)** | `ChatMessageModel` | Modela los mensajes del chat y referencias documentales del Historiador IA. |
| **Frontera (Boundary)** | `LoginScreen` / `TeacherLoginScreen` | Captura credenciales del usuario y valida formato antes de invocar autenticación. |
| **Frontera (Boundary)** | `HomeScreen` / `TeacherDashboardScreen` | Presenta paneles de control con resúmenes reactivos según el rol autenticado. |
| **Frontera (Boundary)** | `ContemporaneaContent` | Despliega escenas históricas de 1964, visor de PDF y galería de imágenes. |
| **Frontera (Boundary)** | `HistorianScreen` | Interfaz conversacional del chat RAG con barra de entrada y tarjetas de citas. |
| **Frontera (Boundary)** | `TeacherEvaluationsScreen` | Cuadrícula de calificaciones, barra de filtros y disparadores de exportación. |
| **Control (Control)** | `AuthService` | Orquesta la autenticación, validación de contraseñas y persistencia de sesión. |
| **Control (Control)** | `AIService` | Coordina la invocación RAG, el fallback a generador local y la consulta a Gemini. |
| **Control (Control)** | `RetrievalEngine` | Ejecuta la tokenización, cálculo BM25 y evaluación de umbrales documentales. |
| **Control (Control)** | `DocumentIndexerService` | Extrae texto de PDFs y administra la colección en memoria de fragmentos RAG. |
| **Control (Control)** | `EvaluationStorageService` | Gestiona el almacenamiento CRUD y cálculos de analíticas grupales docentes. |
| **Control (Control)** | `ReportExportService` | Compone documentos PDF vectorizados y hojas de cálculo CSV bajo norma RFC 4180. |
| **Control (Control)** | `TTSService` | Controla el ciclo de vida del motor de síntesis de voz y la barra flotante. |

---

# 26. Análisis de Relaciones entre Módulos

### 26.1. Relación de Asociación
* La clase [EvaluationStorageService](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/evaluation_storage_service.dart) se asocia con [AcademicEvaluationModel](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/models/academic_evaluation_model.dart), manteniendo una lista de instancias en memoria que serializa y deserializa mediante métodos `toJson()` y `fromJson()`.
* [AIService](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/ai_service.dart) se asocia con [RetrievalEngine](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/rag/retrieval_engine.dart) y [DocumentIndexerService](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/rag/document_indexer_service.dart) para delegar las fases de indexación y búsqueda documental.

### 26.2. Relación de Generalización (Herencia)
* En el framework Flutter, todas las pantallas y componentes visuales heredan de las clases abstractas `StatefulWidget` o `StatelessWidget`.
* Las clases de estado (como `_TeacherEvaluationsScreenState`) extienden de `State<TeacherEvaluationsScreen>` y utilizan mixins como `SingleTickerProviderStateMixin` para el control de pestañas animadas.

### 26.3. Relación de Agregación
* La entidad [ChatMessageModel](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/models/chat_message_model.dart) contiene una agregación de objetos `RAGReference`. Una referencia documental puede existir conceptualmente de forma independiente al mensaje, pero se agrupa en él para sustentar la respuesta de IA.

### 26.4. Concepto de Composición
* Un objeto [EducationalDocumentModel](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/models/document_model.dart) se compone conceptualmente de múltiples fragmentos [DocumentChunk](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/models/rag_chunk_model.dart). Si se elimina el documento de la biblioteca docente, todos sus fragmentos indexados asociados son purgados de la memoria del motor RAG (`removeDocumentChunks(docId)`).

### 26.5. Relaciones Reflexivas y Prevención de Dependencias Circulares
* El sistema evita dependencias circulares mediante un flujo unidireccional: las capas de presentación (`screens/`) consumen la capa de servicios (`services/`), y los servicios manipulan la capa de datos (`models/`). Ningún modelo de datos importa servicios ni componentes visuales.

---

# 27. Modelo OSSIM

### 27.1. Declaración Académica de Estado
El presente apartado corresponde a la sección número 27 de la `PLANTILLA SEMESTRAL INGENIERIA DE SOFTWARE II.pdf` de la Facultad de Ingeniería de Sistemas Computacionales de la Universidad Tecnológica de Panamá. 

En estricto apego a las instrucciones obligatorias de no inventar marcos teóricos ni adoptar arbitrariamente siglas no corroboradas, **este apartado se declara en estado PENDIENTE DE ACLARACIÓN Y VALIDACIÓN CON EL DOCENTE FACILITADOR**.

### 27.2. Posibles Enfoques e Interpretaciones Académicas
A fin de proveer una base técnica rigurosa mientras se recibe la directriz formal de la cátedra, se documentan las tres interpretaciones identificadas en la literatura de ingeniería de software y su aplicación al proyecto Panamá Histórica:

1. **Interpretación A – Gestión y Seguridad de Eventos (Open Source Security Information Management):**
   * *Enfoque:* Modelo de auditoría y monitoreo de eventos de seguridad, privacidad y cumplimiento legal.
   * *Aplicación en Panamá Histórica:* Documentaría el registro de eventos de autenticación, control de accesos a expedientes de menores y trazabilidad de operaciones de exportación de notas según los principios de la **Ley 81 de 2019 de Protección de Datos Personales**.
2. **Interpretación B – Modelo Operativo de Servicios e Interacción (Operational System Services & Interaction Model):**
   * *Enfoque:* Modelado de la orquestación de servicios concurrentes en segundo plano dentro de un sistema abierto.
   * *Aplicación en Panamá Histórica:* Representaría la interacción entre los servicios autónomos del software: la cola de indexación de PDFs, el despachador de síntesis de voz TTS, el pipeline RAG y los mecanismos de fallback entre red y memoria local.
3. **Interpretación C – Modelo de Capas y Servicios de Integración para Sistemas Abiertos:**
   * *Enfoque:* Diagramación de interfaces y contratos de comunicación entre el frontend móvil y futuros microservicios de backend.
   * *Aplicación en Panamá Histórica:* Definiría las especificaciones OpenAPI / REST para conectar la app móvil con las bases de datos de matrícula del Ministerio de Educación (MEDUCA).

*(El equipo de desarrollo formalizará el diagrama y desarrollo de esta sección una vez el docente titular de la cátedra confirme cuál de estos enfoques corresponde a la rúbrica del curso)*.

---

# 28. Documentación de la Arquitectura (Modelo 4+1 de Kruchten)

### 28.1. Fundamentación del Modelo de Arquitectura 4+1
Para describir la arquitectura de Panamá Histórica de manera integral y comprensible para todos los interesados, se adopta el estándar del **Modelo de Vistas 4+1 propuesto por Philippe Kruchten**:

```mermaid
flowchart TD
    subgraph Modelo 4+1 de Kruchten
        V_Logica["Vista Lógica\n(Estructura y Dominio)"]
        V_Desarrollo["Vista de Desarrollo\n(Componentes y Paquetes)"]
        V_Procesos["Vista de Procesos\n(Concurrencia y Flujos)"]
        V_Fisica["Vista Física\n(Despliegue y Hardware)"]
        V_Escenarios["Escenarios (+1)\n(Casos de Uso Centrales)"]
    end

    V_Escenarios --> V_Logica
    V_Escenarios --> V_Desarrollo
    V_Escenarios --> V_Procesos
    V_Escenarios --> V_Fisica
```

1. **Vista Lógica:** Describe las clases, abstracciones y relaciones conceptuales del sistema que satisfacen los requerimientos funcionales de estudiantes y docentes.
2. **Vista de Desarrollo:** Detalla la organización del código fuente en paquetes Dart, módulos del proyecto y dependencias de bibliotecas.
3. **Vista de Procesos:** Analiza el comportamiento dinámico, subprocesos asíncronos (*Futures*, *Streams*) y manejo de concurrencia.
4. **Vista Física (Despliegue):** Modela la topología de hardware, el empaquetado APK y los nodos de almacenamiento en el dispositivo móvil Android.
5. **Vista de Escenarios (+1):** Conjunto de casos de uso críticos que enlazan y validan la consistencia de las cuatro vistas restantes.

---

# 29. Vistas Arquitectónicas Detalladas

### 29.1. Vista Lógica

#### 29.1.1. Diagrama de Clases del Dominio Principal

```mermaid
classDiagram
    direction TB
    class AuthService {
        -_currentUser: UserModel
        +signIn(email, pass): Future~UserModel~
        +signInTeacher(email, pass): Future~UserModel~
        +signOut(): Future~void~
        +updateProfile(): void
    }

    class RetrievalEngine {
        -_indexer: DocumentIndexerService
        +retrieve(query): RetrievalResult
        +normalize(text): String
        +tokenize(text): List~String~
    }

    class AIService {
        -_retrievalEngine: RetrievalEngine
        -_indexer: DocumentIndexerService
        +askHistorian(question): Future~ChatMessageModel~
    }

    class EvaluationStorageService {
        -_evaluations: List~AcademicEvaluationModel~
        +saveEvaluation(eval): Future~void~
        +calculateAverage(list): double
        +calculateDistribution(list): Map
        +generatePedagogicalAlerts(list): List
    }

    class ReportExportService {
        +generatePdfReport(): Future~File~
        +generateExcelReport(): Future~File~
    }

    class TTSService {
        -_tts: FlutterTts
        +speak(text): Future~void~
        +pause(): Future~void~
        +stop(): Future~void~
    }

    AIService --> RetrievalEngine
    TeacherEvaluationsScreen --> EvaluationStorageService
    TeacherEvaluationsScreen --> ReportExportService
    ContemporaneaContent --> TTSService
```

#### 29.1.2. Diagrama de Comunicación entre Capas

```mermaid
flowchart LR
    UI[Capa Presentación\nScreens / Widgets] -->|1. Invocación asíncrona| SVC[Capa Servicios\nControladores Dart]
    SVC -->|2. Instanciación / Validación| DOM[Capa Dominio\nModelos de Datos]
    SVC -->|3. Serialización JSON| PER[Capa Persistencia\nSharedPreferences / File]
    PER -->|4. Retorno de estado| SVC
    SVC -->|5. Renderizado reactivo| UI
```

---

### 29.2. Vista de Desarrollo

#### 29.2.1. Diagrama de Componentes Físicos

```mermaid
componentDiagram
    package "Panamá Histórica (lib/)" {
        [app] as CompApp
        [screens] as CompScreens
        [modules] as CompModules
        [services] as CompServices
        [models] as CompModels
        [widgets] as CompWidgets
    }

    package "Plugins Nativos de Flutter" {
        [flutter_pdfview] as ExtPDFView
        [flutter_tts] as ExtTTS
        [syncfusion_flutter_pdf] as ExtSyncPDF
        [shared_preferences] as ExtPrefs
        [file_picker] as ExtPicker
    }

    CompApp --> CompScreens
    CompScreens --> CompServices
    CompScreens --> CompWidgets
    CompModules --> CompWidgets
    CompServices --> CompModels
    CompServices --> ExtPrefs
    CompServices --> ExtSyncPDF
    CompServices --> ExtTTS
    CompScreens --> ExtPDFView
    CompScreens --> ExtPicker
```

#### 29.2.2. Diagrama de Paquetes del Repositorio

```mermaid
flowchart TD
    subgraph Raíz del Proyecto: lib/
        P_App["app/\n(app.dart, routes.dart, theme.dart)"]
        P_Models["models/\n(10 entidades de dominio)"]
        P_Modules["modules/contemporanea/\n(contenido 1964, visores, tiles)"]
        P_Screens["screens/\n(auth, home, historian, profile, teacher)"]
        P_Services["services/\n(auth, ai, evaluation, report, rag/)"]
        P_Widgets["widgets/\n(app_logo, custom_btn, tts_bar, stat_card)"]
    end

    P_App --> P_Screens
    P_Screens --> P_Services
    P_Screens --> P_Widgets
    P_Modules --> P_Widgets
    P_Services --> P_Models
    P_Modules --> P_Models
```

---

### 29.3. Vista de Procesos

#### 29.3.1. Diagrama de Actividad: Flujo Asíncrono de Consulta RAG y Generación

```mermaid
flowchart TD
    A([Inicio: Pregunta Ingresada]) --> B[Captura de entrada y sanitización básica]
    B --> C[Tokenización y eliminación de stopwords]
    C --> D[Cálculo de similitud BM25 sobre corpus de 183 chunks]
    D --> E{¿Supera Umbrales?\nScore >= 3.2 y Cov >= 0.35}
    
    E -- No --> F[Generar mensaje oficial de abstención]
    F --> K[Desplegar en chat]
    
    E -- Sí --> G{¿API Gemini disponible?}
    G -- Sí (con API Key) --> H[Llamada HTTP a Google Gemini timeout 10s]
    H --> I{¿Respuesta exitosa 200?}
    I -- Sí --> J[Formatear respuesta de Gemini con citas]
    I -- No / Timeout --> L[Conmutar a generador local determinista]
    G -- No (por defecto) --> L
    L --> M[Sintetizar fragmentos y adjuntar referencias bibliográficas]
    M --> K
    J --> K
    K --> N([Fin: Respuesta Desplegada])
```

---

### 29.4. Vista Física o de Despliegue

#### 29.4.1. Diagrama de Despliegue de Hardware y Nodos de Software

```mermaid
flowchart TB
    subgraph Dispositivo Móvil del Usuario [Hardware: Smartphone / Tablet Android]
        subgraph Entorno de Ejecución [Android OS: API 24 a 36]
            subgraph Sandbox de la Aplicación [com.example.panama_historica]
                APK["Panamá Histórica APK\n(Binario Flutter AOT: arm64 / arm32 / x86_64)"]
                
                subgraph Almacenamiento Local [Memoria Flash Privada]
                    XML_Prefs["SharedPreferences XML\n(user_session, evaluations, documents)"]
                    ASSETS_JSON["indexed_chunks.json\n(183 fragmentos pre-indexados)"]
                    PDF_DOCS["Archivos PDF Físicos\n(Base 1964 + Documentos Docentes)"]
                    EXP_DIR["Reportes Generados\n(Actas .pdf y .csv)"]
                end
                
                subgraph Servicios Nativo Android
                    TTS_Engine["Motor Android TextToSpeech\n(Google TTS / Samsung TTS)"]
                    PDF_Renderer["Android Pdfium Native Renderer"]
                end
            end
        end
    end

    subgraph Nube Externa [Servicios Cloud Opcionales - Internet]
        GEMINI["Google Cloud AI\nGemini 1.5 Flash Endpoint"]
        MEDUCA_SVR["Servidor Central MEDUCA\n(Propuesto para Sincronización)"]
    end

    APK --> XML_Prefs
    APK --> ASSETS_JSON
    APK --> PDF_DOCS
    APK --> EXP_DIR
    APK --> TTS_Engine
    APK --> PDF_Renderer
    APK -.->|HTTPS / TLS 1.3 (Opcional)| GEMINI
    APK -.->|REST API (Propuesto)| MEDUCA_SVR
```

---

### 29.5. Escenarios (+1)

#### 29.5.1. Diagrama de Caso de Uso General Integrador
Los escenarios de uso unen y validan las cuatro vistas arquitectónicas:

```mermaid
flowchart LR
    subgraph Escenario 1: Aprendizaje Autónomo del Estudiante
        S1["Estudiante inicia app (Vista Física)\nLee PDF y escucha TTS (Vista Desarrollo)\nPregunta a Historiador IA (Vista Lógica)\nEjecuta RAG en memoria (Vista Procesos)"]
    end

    subgraph Escenario 2: Gestión y Evaluación Docente
        S2["Docente carga PDF local (Vista Desarrollo)\nAsienta nota en SharedPreferences (Vista Lógica)\nCalcula analíticas grupales (Vista Procesos)\nExporta actas PDF/CSV a disco (Vista Física)"]
    end

    E["Estudiante"] --> S1
    D["Docente"] --> S2
```

---

# Glosario de Términos y Siglas

* **ABI (Application Binary Interface):** Interfaz binaria de aplicación que define el conjunto de instrucciones de código máquina para arquitecturas de procesador en Android (`arm64-v8a`, `armeabi-v7a`, `x86_64`).
* **AST (Abstract Syntax Tree):** Árbol de sintaxis abstracta; representación estructural del código fuente utilizada por `flutter analyze` para verificar tipos y reglas de estilo sin ejecutar el software.
* **BM25 (Best Matching 25):** Algoritmo probabilístico y determinista de recuperación de información basado en la frecuencia de términos (TF) y la frecuencia inversa de documentos (IDF).
* **Chunk (Fragmento Documental):** Segmento acotado de texto (800 caracteres en promedio) extraído de un documento histórico y etiquetado con metadatos de página y sección.
* **CRUD:** Acrónimo de *Create, Read, Update, Delete*; operaciones básicas de persistencia de datos (Crear, Leer, Actualizar y Eliminar).
* **CSV (Comma-Separated Values):** Formato de archivo de texto plano para representar datos tabulares, regido formalmente por el estándar RFC 4180.
* **Dart:** Lenguaje de programación orientado a objetos con tipado estático seguro desarrollado por Google, utilizado como base del framework Flutter.
* **Fallback:** Mecanismo automático de tolerancia a fallos que conmuta la ejecución hacia una alternativa funcional secundaria cuando el servicio principal falla o excede el tiempo límite.
* **Flutter:** Framework de código abierto de Google para construir aplicaciones móviles nativas compiladas a partir de una única base de código.
* **Lost Update:** Defecto de concurrencia en el que dos operaciones asíncronas no coordinadas sobrescriben datos recientes con una versión obsoleta por falta de control de versiones.
* **MEDUCA:** Ministerio de Educación de la República de Panamá; entidad gubernamental rectora de los programas curriculares oficiales.
* **MoSCoW:** Técnica de priorización de requerimientos dividida en cuatro categorías: *Must have*, *Should have*, *Could have* y *Won't have*.
* **OCC (Optimistic Concurrency Control):** Control de concurrencia optimista; patrón de diseño que utiliza marcas de tiempo o números de versión para evitar colisiones de escritura asíncrona.
* **OSSIM:** Denominación oficial de la Sección 27 de la plantilla académica de la UTP, mantenida formalmente pendiente de aclaración con la cátedra.
* **RAG (Retrieval-Augmented Generation):** Arquitectura de inteligencia artificial que recupera evidencias fidedignas de una base documental autorizada antes de generar una respuesta pedagógica.
* **RFC 4180:** Especificación técnica del Internet Engineering Task Force (IETF) que define las reglas para la correcta delimitación, entrecomillado y codificación de archivos CSV.
* **SharedPreferences:** Mecanismo de persistencia local no volátil provisto por el sistema operativo Android basado en archivos XML de clave-valor.
* **Stopwords:** Palabras vacías en lenguaje natural (artículos, preposiciones, pronombres) que se descartan durante la tokenización para optimizar la relevancia de búsqueda.
* **TTS (Text-to-Speech):** Tecnología de síntesis de voz que convierte texto digital en habla audible a través de los sintetizadores del dispositivo móvil.
* **UTF-8 BOM (Byte Order Mark):** Marca de orden de bytes (`\uFEFF`) situada al inicio de un archivo de texto para forzar a programas como Microsoft Excel a interpretar acentos en español sin corrupción de caracteres.
* **UTP:** Universidad Tecnológica de Panamá; institución académica donde se desarrolla el proyecto en la Facultad de Ingeniería de Sistemas Computacionales.

---

# Anexo Técnico: Registro de Defectos y Oportunidades de Mejora

En cumplimiento de la instrucción obligatoria de no ocultar fallas técnicas, a continuación se documentan los **27 defectos identificados en las pruebas de caja blanca** del laboratorio (215 aprobadas, 27 fallidas; 88.84% de éxito), los cuales representan la hoja de ruta de mantenimiento correctivo del software:

| Módulo del Sistema | Prueba Fallida | Defecto Identificado | Causa Raíz en Código | Recomendación Arquitectónica |
| :--- | :---: | :--- | :--- | :--- |
| **Evaluaciones** | Test 13 | Sobrescritura asíncrona de notas (*Lost Update*). | `saveEvaluation` no valida estampa de tiempo ni versión incremental. | Implementar control de concurrencia optimista con campo `versionId` en el modelo. |
| **Evaluaciones** | Test 14 | Comillas dobles en actividades rompen el CSV. | `generateExcelReport` no duplica comillas (`""`) según la norma RFC 4180. | Aplicar sanitización estricta con `.replaceAll('"', '""')` en todos los campos exportados. |
| **Evaluaciones** | Test 15 | Corrupción de lista en memoria ante fallo de guardado. | La lista en memoria se muta antes de confirmar `setString` en disco. | Implementar patrón transaccional con reversión (*rollback*) en bloque `catch`. |
| **Historiador IA** | Test 13 | Consultas simultáneas intercalan turnos de chat. | `_messages.add` se invoca concurrentemente sin sincronización. | Implementar cola de mensajes secuencial (*FIFO*) o candado asíncrono (*Mutex*). |
| **Historiador IA** | Test 14 | Falta de identificador de correlación en mensajes. | `ChatMessageModel` carece de atributo `replyToId` o `correlationId`. | Incorporar identificador de correlación en el modelo para ordenar respuestas fuera de orden. |
| **Historiador IA** | Test 15 | Consultas RAG en vuelo no se cancelan al salir. | `AIService` no implementa señal de aborto (`CancellationToken`). | Exponer método de cancelación que invoque `http.Client.close()` al desmontar la vista. |
| **Gestión Documental** | Test 10 | `deleteDocument` falla silenciosamente ante ID inválido. | Retorna booleano `false` en lugar de lanzar una excepción descriptiva. | Estandarizar el lanzamiento de `DocumentNotFoundException`. |
| **Gestión Documental** | Test 13 | Flag `isIndexed` se marca en `true` si falla la extracción. | Asignación prematura del estado antes de evaluar el conteo de fragmentos. | Condicionar el flag a que `addedChunks > 0`. |
| **Gestión Documental** | Test 14 | `updateDocument` no realiza inserción (*upsert*). | Falla si el documento no preexiste en la colección local. | Incorporar lógica de inserción si el ID no se encuentra en el índice actual. |
| **Autenticación** | Test 6 | Permite acceso docente a correos con subcadena "profesor". | Comprobación laxa `cleanEmail.contains('profesor')`. | Restringir el acceso a dominios oficiales estrictos (`@meduca.gob.pa`). |
| **Autenticación** | Test 8 | Genera usuario mock para credenciales inexistentes. | Fallback permisivo en `signIn` para pruebas tempranas. | Rechazar credenciales no registradas con `InvalidCredentialsException`. |
| **Autenticación** | Test 13 | Inconsistencia en mensajes de excepción de credenciales. | Mensajes dispares entre `signIn` y `signInTeacher`. | Estandarizar el catálogo de mensajes de error de autenticación. |
| **Contenido 1964** | Test 13 | Descargas duplicadas simultáneas del mismo módulo. | `DownloadService` no bloquea streams de descarga concurrentes. | Implementar mapa de streams activos para reutilizar la descarga en curso. |
| **Contenido 1964** | Test 14 | `pauseDownload` no congela el progreso asíncrono. | El temporizador periódico de simulación no se detiene al pausar. | Cancelar explícitamente el objeto `Timer` o pausar la suscripción del stream. |
| **Contenido 1964** | Test 15 | `ModuleDetailScreen` arroja `RangeError` por índice 2. | Acceso fijo a índice `[2]` en lista que solo contiene un módulo. | Comprobar longitud de la lista antes del acceso posicional. |
| **Seguimiento** | Test 10 | `addStudent` acepta nombres y correos vacíos. | Ausencia de validaciones de obligatoriedad en el método. | Incorporar guardas que lancen `ArgumentError` ante cadenas vacías. |
| **Seguimiento** | Test 11 | Bitácora grupal sin ordenamiento cronológico. | Concatena actividades sin aplicar `sort()` por fecha. | Ordenar la bitácora resultante mediante `DateTime.parse()`. |
| **Seguimiento** | Test 14 | Directorio carece de método de reinicio/vaciado. | Falta de método `resetForTesting()` en el singleton. | Exponer método de vaciado para pruebas de aislamiento. |
| **Progreso** | Test 9 | Peticiones asíncronas causan *Lost Update* en página PDF. | `setPdfLastPage` no verifica que la página nueva sea mayor a la anterior. | Forzar monotonicidad: actualizar únicamente si `newPage > currentPage`. |
| **Progreso** | Test 13 | `markMaterialAsViewed` acepta IDs en blanco. | No valida si el identificador del material es una cadena vacía. | Rechazar identificadores vacíos con validación de expresiones regulares. |
| **Progreso** | Test 15 | `ContentService.markAsViewed` carece de rollback atómico. | No restablece el estado del material si falla el almacenamiento. | Implementar patrón transaccional con reversión de estado en memoria. |
| **Perfil y Ajustes** | Test 5 | `updateProfile` acepta correos malformados. | No implementa validación sintáctica de formato de correo. | Validar correos con la expresión regular oficial de la norma RFC 5322. |
| **Perfil y Ajustes** | Test 9 | Preferencias en `SettingsScreen` no se persisten en disco. | Los interruptores de la UI se manejan únicamente con `setState`. | Enlazar los cambios con claves específicas en `SharedPreferences`. |
| **Perfil y Ajustes** | Test 12 | `AuthService.updateProfile` es de tipo `void`. | Firma de método síncrona que impide el uso de `await`. | Refactorizar la firma a `Future<void>` para sincronización transaccional. |
| **Narración TTS** | Test 13 | Múltiples pulsaciones rápidas colisionan llamadas nativas. | Falta de protección contra pulsaciones rápidas (*debounce/mutex*). | Implementar bandera booleana `_isSpeaking` o cola de exclusión mutua. |
| **Narración TTS** | Test 14 | Progreso se calcula con temporizador periódico artificial. | No utiliza el callback nativo `setProgressHandler` del motor. | Sincronizar el avance mediante los eventos oficiales de `flutter_tts`. |
| **Narración TTS** | Test 15 | Fallos del motor nativo se silencian con `stop()`. | El manejador de errores apaga el audio sin exponer mensaje a UI. | Exponer una variable reactiva `errorMessage` y emitir notificación. |

"@

[System.IO.File]::AppendAllText($mdPath, $p5, [System.Text.Encoding]::UTF8)
Write-Host "Parte 5 completada exitosamente."
