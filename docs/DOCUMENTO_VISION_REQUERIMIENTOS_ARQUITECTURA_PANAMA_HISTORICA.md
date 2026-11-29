# DOCUMENTO DE VISIÓN, REQUERIMIENTOS Y ARQUITECTURA DE SOFTWARE
## PROYECTO: PANAMÁ HISTÓRICA

---

**UNIVERSIDAD TECNOLÓGICA DE PANAMÁ**  
**FACULTAD DE INGENIERÍA DE SISTEMAS COMPUTACIONALES**  
**DEPARTAMENTO DE PROGRAMACIÓN DE COMPUTADORAS**  
**LICENCIATURA EN INGENIERÍA DE SOFTWARE**  
**ASIGNATURA:** INGENIERÍA DE SOFTWARE II  

**Estudiante / Autor:** Daniel Ubarte (Cédula / Correo: daniel.ubarte@utp.ac.pa)  
**Docente Facilitador:** Prof. C. Pinzón  
**Fecha:** Noviembre de 2026  
**Ubicación del Repositorio:** C:\Users\Daniel Ubarte\Documents\Proyecto_ISA  
**Versión del Software:** Release 1.0.0+1  

---

### Historial de Versiones

| Fecha | Versión | Autor | Organización | Descripción del Cambio |
| :---: | :---: | :---: | :---: | :--- |
| **20/09/2026** | 0.1 | Daniel Ubarte | UTP - FISC | Estructura base inicial del proyecto en Flutter, navegación por rutas y configuración inicial de plataforma Android. |
| **22/10/2026** | 0.5 | Daniel Ubarte | UTP - FISC | Integración del módulo de contenido histórico "Panamá Contemporánea" (Gesta del 9 de enero de 1964) y prototipo del motor RAG local. |
| **07/11/2026** | 0.9 | Daniel Ubarte | UTP - FISC | Incorporación de los módulos para el rol Docente: gestión de biblioteca documental, registro de evaluaciones, analíticas y reportes. |
| **29/11/2026** | 1.0 | Daniel Ubarte | UTP - FISC | Versión auditada y validada técnicamente. Cobertura de 242 pruebas de caja blanca y elaboración del Documento Integral de Visión y Arquitectura. |

### Información del Proyecto

| Parámetro | Detalle Institucional |
| :--- | :--- |
| **Empresa / Organización** | Universidad Tecnológica de Panamá (FISC) / MEDUCA (Ámbito Curricular) |
| **Nombre del Proyecto** | Panamá Histórica - Aplicación Móvil Educativa con Asistente RAG |
| **Fecha de Preparación** | 29 de noviembre de 2026 |
| **Cliente / Beneficiario** | Estudiantes y Docentes de Historia de Panamá de Educación Media (11° Grado) |
| **Patrocinador Principal** | Pendiente de formalización institucional (Área Curricular de Ciencias Sociales - MEDUCA) |
| **Líder de Proyecto** | Daniel Ubarte (Estudiante Desarrollador) |
| **Líder de Análisis y Arquitectura** | Daniel Ubarte (Estudiante Desarrollador) |

### Cuadro de Aprobaciones

| Nombre y Apellido | Cargo | Departamento u Organización | Fecha | Firma |
| :--- | :--- | :--- | :---: | :---: |
| **Daniel Ubarte** | Desarrollador y Analista de Software | FISC - Universidad Tecnológica de Panamá | 29/11/2026 | *Aprobado (Autor)* |
| **Prof. C. Pinzón** | Docente Titular de la Asignatura | Depto. de Programación - UTP | Pendiente | __________________ |
| **Representante Curricular** | Supervisor de Ciencias Sociales | Ministerio de Educación (MEDUCA) | Pendiente | __________________ |

---

# 1. Propósito

### 1.1. Nombre del Proyecto
El software documentado en la presente especificación técnica se denomina oficialmente **Panamá Histórica** (identificador técnico en el compilador: panama_historica, com.example.panama_historica).

### 1.2. Descripción del Software
Panamá Histórica es una aplicación móvil nativa desarrollada con el framework **Flutter** y el lenguaje de programación **Dart**. Su objetivo fundamental es enriquecer la experiencia de aprendizaje de la historia patria panameña en estudiantes de educación media (undécimo grado), mediante el acceso a contenidos digitales fidedignos, visualización nativa de documentos y fotografías históricas testimoniales, narración asistida por síntesis de voz (Text-to-Speech) y un asistente pedagógico inteligente denominado **Historiador IA**, fundamentado en una arquitectura de Recuperación Aumentada por Generación (RAG) determinista que opera sin alucinaciones y prioriza la ejecución local (*offline-first*).

Asimismo, el software integra un subsistema administrativo para el rol **Docente**, el cual permite gestionar la biblioteca documental en formato PDF, registrar calificaciones académicas, visualizar analíticas grupales de rendimiento y exportar informes oficiales en formatos PDF y hojas de cálculo CSV estructuradas.

### 1.3. Versión o Release
La versión documentada corresponde al **Release 1.0.0+1**, configurada en el archivo pubspec.yaml, ejecutándose en el entorno de desarrollo sobre el motor **Flutter 3.47.5 (channel stable)** y **Dart Tools 3.13.4**.

### 1.4. Componentes Cubiertos por el Documento
El presente documento abarca la totalidad del sistema de software desarrollado en el repositorio, incluyendo:
1. **Módulo de Autenticación y Control de Sesión Local:** Gestión de credenciales, roles institucionales (student y 	eacher) y persistencia no volátil de sesión.
2. **Módulo del Estudiante:** Pantalla principal (Dashboard), navegación por módulos históricos, lectura interactiva del 9 de enero de 1964, visor nativo de PDF (lutter_pdfview), visor de fotografías y panel de seguimiento de avance personal.
3. **Módulo de Accesibilidad:** Motor de síntesis de voz (lutter_tts) con barra flotante de reproducción, pausa y control dinámico de velocidad.
4. **Módulo del Historiador IA:** Motor de recuperación léxico-semántica BM25 adaptado al español, control de umbrales documentales estrictos, motor de generación pedagógica local y adaptador de fallback a Gemini API.
5. **Módulo del Docente:** Dashboard administrativo, directorio de estudiantes, gestión documental (CRUD local), módulo de evaluación y analíticas, y servicio de exportación oficial a PDF y CSV.
6. **Módulo de Persistencia y Modelos de Dominio:** Entidades de datos serializadas en SharedPreferences y corpus documental pre-indexado en archivos JSON estáticos.

### 1.5. Objetivo de la Documentación
El propósito de esta especificación es formalizar los requerimientos funcionales, no funcionales, reglas de negocio, modelos de casos de uso, modelos conceptuales y la arquitectura de software basada en el modelo **4+1 Vistas de Kruchten**. Esta documentación sirve como línea base técnica rigurosa y auditable para el mantenimiento, evolución y potencial despliegue institucional del sistema ante el Ministerio de Educación (MEDUCA) y la Universidad Tecnológica de Panamá.

---

# 2. Alcance del Producto / Software

### 2.1. Propósito General
Transformar la metodología tradicional de enseñanza y consulta de la historia patria en las aulas panameñas mediante una herramienta tecnológica móvil, interactiva, accesible y verificable que fomente el pensamiento crítico y el sentido de identidad nacional.

### 2.2. Problema que Busca Resolver
La enseñanza de la historia en el nivel medio en Panamá enfrenta diversos obstáculos documentados:
* **Desconexión con los formatos tradicionales:** Los libros impresos y fotocopias suelen percibirse como estáticos, carentes de dinamismo e inaccesibles fuera del aula.
* **Proliferación de desinformación:** Al buscar hechos históricos en Internet o en asistentes de IA generativa comerciales, los estudiantes están expuestos a imprecisiones cronológicas, interpretaciones foráneas y alucinaciones no contrastadas con fuentes panameñas.
* **Sobrecarga en la gestión docente:** Los profesores carecen de herramientas móviles unificadas para vincular lecturas digitales específicas con el registro de calificaciones y la emisión rápida de actas académicas.

### 2.3. Beneficios para Estudiantes y Docentes
* **Para los Estudiantes:**
  * Acceso autónomo a documentos primarios (como el texto de Wendy Tribaldos sobre el 9 de enero de 1964) sin costo de suscripción.
  * Respuestas inmediatas y pedagógicas mediante el Historiador IA, con citas explícitas de página y sección.
  * Inclusión mediante narración por voz para estudiantes con dificultades visuales o estilos de aprendizaje auditivo.
* **Para los Docentes:**
  * Incorporación ágil de nuevo material en formato PDF para enriquecer el plan de estudio.
  * Cuantificación automática de notas y desglose en niveles de desempeño (Sobresaliente, Bueno, Regular, Requiere Refuerzo).
  * Generación en un solo clic de actas en PDF institucional y hojas de cálculo listas para Microsoft Excel.

### 2.4. Objetivos y Metas del Software
* **Objetivo General:** Desarrollar y validar una solución móvil educativa multiplataforma orientada a estudiantes y docentes de 11° grado, que integre contenido histórico curricular, procesamiento de lenguaje natural local y herramientas de evaluación docente.
* **Objetivos Específicos:**
  1. Implementar un lector nativo de documentos históricos en PDF con soporte de narración auditiva (TTS).
  2. Diseñar un motor de recuperación de información (RAG) con umbrales de abstención documental estrictos ( \ge 3.2$).
  3. Proveer al docente un sistema de registro y exportación de calificaciones en formatos PDF y CSV (RFC 4180).
  4. Demostrar la viabilidad de una arquitectura *offline-first* para entornos escolares con conectividad intermitente.

### 2.5. Delimitación del Alcance y Limitaciones Actuales
* **Alcance Actual (Versión 1.0.0+1):**
  * Plataforma Android (minSdk 24, compileSdk 36, targetSdk 36 - Android 16).
  * Módulo histórico especializado implementado al 100%: "Panamá Contemporánea" (9 de enero de 1964).
  * Base de conocimientos pre-indexada de 183 fragmentos documentales estáticos.
  * Persistencia local de notas, sesión y documentos mediante SharedPreferences.
* **Limitaciones Técnicas Identificadas (No Ocultadas):**
  * La indexación de nuevos PDFs cargados por el docente es volátil (reside en la RAM del singleton y no se persiste a disco tras reiniciar la app).
  * El directorio de alumnos opera sobre 5 perfiles semilla en memoria sin conexión a bases de datos de matrícula escolar.
  * No existe un servidor backend activo en la nube; la sincronización remota es un contrato cliente pendiente de despliegue.
  * Se excluye explícitamente la Realidad Aumentada (AR Foundation / Unity) por directriz del proyecto.

---

# 3. Referencias

| Título de la Referencia | Autor / Organización | Versión / Fecha | Ubicación / Identificador |
| :--- | :--- | :---: | :--- |
| **Plantilla Semestral de Ingeniería de Software II** | Facultad de Ingeniería de Sistemas Computacionales (UTP) | 2026 | PLANTILLA SEMESTRAL INGENIERIA DE SOFTWARE II.pdf |
| **Ley 81 de 2019 sobre Protección de Datos Personales** | Asamblea Nacional de la República de Panamá | 26 de marzo de 2019 | Gaceta Oficial Digital N° 28741-A |
| **El 9 de enero de 1964: lo que no me contaron** | Wendy Tribaldos (Investigación Documental) | 2023 | ssets/modules/contemporanea/documents/PDF_9 ENERO 1964_WTRIBALDOS_2023.pdf |
| **Common Format and MIME Type for CSV Files (RFC 4180)** | Y. Shafranovich / Internet Engineering Task Force (IETF) | Octubre de 2005 | IETF Standards Track RFC 4180 |
| **Flutter Framework Documentation & Engine Specs** | Google LLC / Flutter Authors | v3.47.5 (2026) | https://docs.flutter.dev |
| **Dart Language and Tools Reference Manual** | Google LLC / Dart Team | v3.13.4 (2026) | https://dart.dev |
| **Android Developer API Reference (API Level 36)** | Google LLC / Android Open Source Project (AOSP) | Android 16 (2026) | https://developer.android.com |
| **Syncfusion Flutter PDF Library User Guide** | Syncfusion Inc. | v35.1.41 (2026) | https://help.syncfusion.com/flutter/pdf/overview |
| **Informe de Pruebas de Caja Blanca - Panamá Histórica** | Daniel Ubarte (Auditoría de Calidad UTP) | Noviembre de 2026 | [Informe_Pruebas_Caja_Blanca_Panama_Historica.docx](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/Informe_Pruebas_Caja_Blanca_Panama_Historica.docx) |

---

# 4. Funcionalidades del Producto

Las funcionalidades del sistema han sido auditadas directamente contra el código fuente, catalogándose con estricta veracidad técnica:

### 4.1. Funcionalidades Totalmente Implementadas y Operativas (12 en total):
1. **Autenticación y Control de Sesión:** Validación de credenciales locales para los roles student y 	eacher, con persistencia en SharedPreferences ([lib/services/auth_service.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/auth_service.dart)).
2. **Dashboard del Estudiante:** Interfaz principal con saludo, estadísticas de horas de estudio, documentos leídos y acceso a módulos temáticos ([lib/screens/home/home_screen.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/screens/home/home_screen.dart)).
3. **Dashboard del Docente:** Panel administrativo centralizado con acceso a documentos, expediente de alumnos y evaluaciones ([lib/screens/teacher/teacher_dashboard_screen.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/screens/teacher/teacher_dashboard_screen.dart)).
4. **Contenido Histórico Especializado (1964):** Módulo temático de Panamá Contemporánea con escenas cronológicas y textos formativos ([lib/modules/contemporanea/contemporanea_content.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/modules/contemporanea/contemporanea_content.dart)).
5. **Visor Nativo de Documentos PDF:** Renderizador integrado de documentos históricos basado en lutter_pdfview con salto de página ([lib/modules/contemporanea/widgets/pdf_viewer_widget.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/modules/contemporanea/widgets/pdf_viewer_widget.dart)).
6. **Visor de Fotografías Testimoniales:** Modal interactivo para inspección visual de imágenes históricas del 9 de enero ([lib/modules/contemporanea/widgets/image_viewer_widget.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/modules/contemporanea/widgets/image_viewer_widget.dart)).
7. **Narración Asistida por Voz (TTS):** Síntesis de voz en español mediante lutter_tts con controles flotantes de reproducción y pausa ([lib/services/tts_service.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/tts_service.dart)).
8. **Historiador IA con Motor RAG Local:** Asistente conversacional con algoritmo BM25 sobre 183 fragmentos locales y citas documentales ([lib/services/rag/retrieval_engine.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/rag/retrieval_engine.dart)).
9. **Gestión Documental Docente (CRUD Local):** Catálogo para registrar, visualizar y eliminar documentos en el dispositivo ([lib/services/document_storage_service.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/document_storage_service.dart)).
10. **Registro y Edición de Calificaciones:** Formulario modal docente para asentar calificaciones numéricas (0-100 pts) y nivel de logro ([lib/services/evaluation_storage_service.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/evaluation_storage_service.dart)).
11. **Cálculo de Analíticas Académicas:** Algoritmos matemáticos en memoria para cálculo de promedio, varianza y alertas de rezago ([lib/services/evaluation_storage_service.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/evaluation_storage_service.dart)).
12. **Generación y Exportación de Reportes:** Creación de documentos oficiales en PDF binario (syncfusion_flutter_pdf) y hojas de cálculo CSV estructuradas ([lib/services/report_export_service.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/report_export_service.dart)).

### 4.2. Funcionalidades Parcialmente Implementadas (6 en total):
13. **Perfil de Usuario:** Visualiza los datos de sesión, pero el método de edición en AuthService es síncrono (oid) e impide transaccionalidad asíncrona.
14. **Configuración de Preferencias:** Los ajustes de interfaz en SettingsScreen solo residen en el estado del widget (setState) y se pierden al cerrar la app.
15. **Seguimiento de Progreso de Lectura:** Registra y persiste la última página del PDF, pero es vulnerable a *Lost Updates* ante peticiones asíncronas desordenadas.
16. **Directorio y Seguimiento de Estudiantes:** Posee lógica de métricas grupales pero opera sobre 5 perfiles fijos en memoria sin persistencia local ni matrícula.
17. **Indexación Dinámica de Nuevos Documentos:** Extrae texto de PDFs cargados por el profesor hacia la memoria RAM, pero los fragmentos no se guardan en disco.
18. **Integración con Gemini API y Sincronización Remota:** Contratos cliente HTTP definidos en código, pero inactivos por defecto al no suministrarse claves ni URLs de servidor remoto.

### 4.3. Funcionalidades Planificadas / Propuestas para Futuras Versiones (3 en total):
19. **Módulos Curriculares Adicionales:** Incorporación de contenidos formativos de Época Prehispánica, Colonial y Unión a Colombia.
20. **Base de Datos Relacional Integrada (SQL):** Migración desde SharedPreferences hacia SQLite/PostgreSQL para integridad referencial.
21. **Sistema de Cuestionarios Autónomos para Estudiantes:** Módulo de trivias y autoevaluación interactiva con puntaje automático.

---

# 5. Visión General

Panamá Histórica articula pedagogía y tecnología mediante una arquitectura móvil dividida en capas limpias:

`
┌────────────────────────────────────────────────────────────────────────┐
│                      CAPA DE PRESENTACIÓN (UI)                         │
│  Dashboards (Estudiante / Docente) • Visores PDF/Img • Chat RAG • TTS  │
├────────────────────────────────────────────────────────────────────────┤
│                       CAPA DE CONTROL Y SERVICIOS                      │
│   AuthService • AIService • RetrievalEngine • EvaluationStorageService │
├────────────────────────────────────────────────────────────────────────┤
│                       CAPA DE MODELOS Y DOMINIO                        │
│   UserModel • DocumentModel • AcademicEvaluation • RAGChunkModel       │
├────────────────────────────────────────────────────────────────────────┤
│                 CAPA DE PERSISTENCIA Y RECURSOS LOCALES                │
│    SharedPreferences • indexed_chunks.json • Archivos Locales PDF      │
└────────────────────────────────────────────────────────────────────────┘
`

El software prioriza la ejecución autónoma en el dispositivo del alumno. Cuando un estudiante realiza una consulta en el chat del Historiador IA, el sistema no recurre a la web abierta; busca en milisegundos coincidencias en el corpus de fragmentos autorizados por el docente. Si no existe respaldo documental fehaciente, el sistema aplica una política de abstención pedagógica. Al mismo tiempo, el docente dispone de herramientas que eliminan el cálculo manual de notas y simplifican la rendición de cuentas institucionales ante MEDUCA.

---

# 6. Clases y Características de Usuarios

En apego estricto a las entidades implementadas en el código (UserRole), se identifican exclusivamente dos actores humanos externos:

### 6.1. Estudiante (Actor Externo)
* **Perfil:** Estudiantes adolescentes cursando el 11° grado de educación media (15 a 17 años).
* **Nivel de Experiencia Técnica:** Usuario cotidiano de dispositivos móviles inteligentes (Android).
* **Frecuencia de Uso:** Alta (dentro del horario de clases y durante jornadas de estudio domiciliario).
* **Permisos y Privilegios en el Sistema:**
  * Inicio de sesión como estudiante y visualización de su propio perfil.
  * Acceso irrestricto a los módulos de contenido histórico autorizados.
  * Interacción completa con el visor PDF, galería fotográfica y reproductor TTS.
  * Envío de preguntas ilimitadas al Historiador IA.
  * Consulta de su propio progreso de lectura acumulado.
  * **Restricción estricta:** Bloqueo absoluto de acceso a pantallas docentes, carga de documentos y alteración de calificaciones.

### 6.2. Docente (Actor Externo)
* **Perfil:** Profesores de la cátedra de Historia de Panamá en colegios oficiales y particulares.
* **Nivel de Experiencia Técnica:** Medio a básico (manejo de aplicaciones ofimáticas y correo).
* **Frecuencia de Uso:** Regular (durante periodos de evaluación y planificación académica semanal).
* **Permisos y Privilegios en el Sistema:**
  * Acceso al panel institucional mediante credenciales docentes autorizadas (@meduca.gob.pa).
  * Gestión documental: Cargar nuevos documentos PDF desde el almacenamiento del dispositivo, clasificarlos y eliminarlos.
  * Indexación automática de textos para alimentar el conocimiento del Historiador IA.
  * Registro, edición y eliminación de calificaciones académicas de los estudiantes asignados.
  * Acceso al módulo de analíticas grupales y alertas pedagógicas tempranas.
  * Generación y exportación de informes oficiales en PDF y hojas de cálculo CSV estructuradas.

### 6.3. Administrador del Sistema (Rol Propuesto - No Implementado)
* **Aclaración Académica:** En el código actual **NO existe una clase, enum o pantalla para el rol Administrador**. En el modelo conceptual futuro se plantea como un actor técnico encargado de gestionar altas institucionales en un eventual servidor central, pero no interactúa con la aplicación móvil actual.

---

# 7. Entorno Operativo

La configuración del entorno de ejecución ha sido verificada en ndroid/app/build.gradle.kts, pubspec.yaml y el motor del SDK:

| Componente del Entorno | Versión / Parámetro Técnico | Evidencia / Origen |
| :--- | :--- | :--- |
| **Framework Base** | Flutter 3.47.5 (Channel Stable) | Motor instalado en C:\src\flutter |
| **Lenguaje de Programación** | Dart 3.13.4 (DevTools 2.60.0) | Compilador nativo Dart Tools |
| **Restricción de SDK en Proyecto** | sdk: '>=3.0.0 <4.0.0' | [pubspec.yaml:7](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/pubspec.yaml#L7) |
| **Sistema Operativo Objetivo** | Android (AOSP) | Plataforma móvil principal soportada |
| **Nivel de API Mínimo (minSdk)** | **API 24 (Android 7.0 Nougat)** | FlutterExtension.minSdkVersion = 24 en Flutter Gradle Plugin |
| **Nivel de API Destino (	argetSdk)** | **API 36 (Android 16 - Baklava)** | [android/app/build.gradle.kts:23](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/android/app/build.gradle.kts#L23) |
| **Compilación de Plataforma (compileSdk)** | **API 36** (Build Tools 36.0.0) | [android/app/build.gradle.kts:9](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/android/app/build.gradle.kts#L9) |
| **Entorno Java / Kotlin** | OpenJDK 17 (JavaVersion.VERSION_17, jvmTarget = JVM_17) | [android/app/build.gradle.kts:13,47](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/android/app/build.gradle.kts#L13-L47) |
| **Arquitecturas de CPU en APK** | rm64-v8a, rmeabi-v7a, x86_64 | Verificado inspeccionando binarios en pp-debug.apk |
| **Mecanismo de Persistencia Local** | SharedPreferences (Almacenamiento no volátil XML Android) | Plugin oficial shared_preferences: ^2.2.2 |
| **Manejo de Rutas Locales** | Almacenamiento privado de aplicación (path_provider: ^2.1.2) | Directorio getApplicationDocumentsDirectory() |
| **Permisos de Plataforma Declarados** | Almacenamiento local, audio/altavoz y acceso a red | ndroid/app/src/main/AndroidManifest.xml |

---

# 8. Requerimientos Funcionales

Los requerimientos funcionales se encuentran organizados por módulos del sistema, asignando a cada uno un identificador unívoco y detallando su comportamiento:

### 8.1. Módulo de Autenticación y Control de Sesión

#### RF-AUT-001: Inicio de Sesión Diferenciado por Roles
* **Prioridad:** Alta.
* **Acción Iniciadora:** El usuario introduce su correo electrónico y contraseña en la pantalla de acceso ([lib/screens/auth/login_screen.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/screens/auth/login_screen.dart)).
* **Comportamiento Esperado:** El sistema valida las credenciales contra el catálogo local de AuthService. Si el correo contiene dominio institucional docente o credencial registrada, inicializa la sesión con UserRole.teacher y redirige al Dashboard Docente; en caso contrario, asigna UserRole.student y redirige al Dashboard Estudiantil.
* **Manejo de Errores:** Si los campos están vacíos o la contraseña no coincide, emite una excepción que se muestra en un SnackBar descriptivo en la interfaz.

#### RF-AUT-002: Registro de Estudiantes
* **Prioridad:** Media.
* **Acción Iniciadora:** El estudiante completa el formulario en [lib/screens/auth/register_screen.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/screens/auth/register_screen.dart).
* **Comportamiento Esperado:** Registra un nuevo perfil estudiantil asignando rol inmutable de estudiante, evitando la autoasignación de privilegios docentes.

#### RF-AUT-003: Persistencia de Sesión Activa
* **Prioridad:** Alta.
* **Acción Iniciadora:** Inicio exitoso de sesión o apertura de la aplicación desde el estado cerrado.
* **Comportamiento Esperado:** Almacena la entidad del usuario en formato JSON en SharedPreferences (user_session). Al reiniciar la app, SplashScreen verifica la clave y restaura la sesión sin solicitar credenciales nuevamente.

---

### 8.2. Módulo de Contenido Histórico (Panamá Contemporánea)

#### RF-HIS-001: Navegación Cronológica de Escenas de 1964
* **Prioridad:** Alta.
* **Acción Iniciadora:** El estudiante selecciona el módulo de Panamá Contemporánea en el catálogo temático.
* **Comportamiento Esperado:** Carga y despliega en tarjetas dinámicas los hechos históricos del 9, 10 y 11 de enero de 1964, mostrando títulos, fechas, extractos y fuentes documentales verificadas ([lib/modules/contemporanea/contemporanea_content.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/modules/contemporanea/contemporanea_content.dart)).

#### RF-HIS-002: Visualización Nativa de Documentos Históricos en PDF
* **Prioridad:** Alta.
* **Acción Iniciadora:** El estudiante pulsa sobre el botón de lectura del documento de investigación de Wendy Tribaldos.
* **Comportamiento Esperado:** Inicializa el componente PdfViewerWidget utilizando la librería nativa lutter_pdfview, permitiendo paginación táctil, salto numérico de página y visualización de número de página actual.

#### RF-HIS-003: Galería Testimonial de Imágenes Históricas
* **Prioridad:** Media.
* **Acción Iniciadora:** El estudiante selecciona una fotografía histórica dentro del contenido temático.
* **Comportamiento Esperado:** Abre un visor modal a pantalla completa (ImageViewerWidget) con capacidades de zoom interactivo, créditos de la fuente y pie de foto histórico.

---

### 8.3. Módulo de Inteligencia Artificial (Historiador IA con RAG)

#### RF-IA-001: Interfaz Conversacional de Consulta Histórica
* **Prioridad:** Alta.
* **Acción Iniciadora:** El estudiante redacta una duda sobre los sucesos de 1964 en [lib/screens/historian/historian_screen.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/screens/historian/historian_screen.dart).
* **Comportamiento Esperado:** Incorpora el mensaje a la lista visual e invoca asíncronamente a AIService.askHistorian(), mostrando un indicador de procesamiento.

#### RF-IA-002: Recuperación Semántica y Evaluación de Umbrales Documentales
* **Prioridad:** Alta.
* **Acción Iniciadora:** Recepción de la consulta textual en RetrievalEngine.retrieve().
* **Comportamiento Esperado:** Normaliza el texto, elimina stopwords en español y computa la relevancia de los 183 fragmentos pre-indexados mediante el algoritmo BM25 ( = 1.2, b = 0.75$). Aplica bonificaciones por coincidencia de frase exacta (+4.5) y coincidencia de sección (+1.5).

#### RF-IA-003: Abstención Estricta ante Consultas Fuera de Dominio
* **Prioridad:** Crítica.
* **Acción Iniciadora:** El motor BM25 obtiene una puntuación máxima menor al umbral (	opScore < 3.2) o una cobertura léxica deficiente (coverageRatio < 0.35).
* **Comportamiento Esperado:** El sistema detiene la generación de IA y retorna inmediatamente el mensaje oficial de abstención: *"No encuentro información suficiente en los documentos históricos autorizados para responder con certeza..."*, impidiendo la generación de datos inventados.

#### RF-IA-004: Síntesis Pedagógica con Citas Documentales
* **Prioridad:** Alta.
* **Acción Iniciadora:** Superación exitosa de los umbrales de evidencia.
* **Comportamiento Esperado:** Ensambla la respuesta mediante RAGResponseGenerator.generate() incorporando fichas de referencia con título del documento, sección, número de página y extracto textual fidedigno. Si se configura GEMINI_API_KEY, intenta la generación aumentada por la API de Gemini; ante fallo o timeout, ejecuta el generador local de forma transparente.

---

### 8.4. Módulo de Accesibilidad y Narración por Voz (TTS)

#### RF-TTS-001: Narración en Tiempo Real de Contenidos
* **Prioridad:** Alta.
* **Acción Iniciadora:** El usuario activa el botón flotante de narración por voz ([lib/widgets/tts_floating_bar.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/widgets/tts_floating_bar.dart)).
* **Comportamiento Esperado:** TTSService configura el motor lutter_tts con idioma es-ES o es-PA y comienza la lectura auditiva del texto activo en pantalla.

#### RF-TTS-002: Controles Flotantes de Reproducción y Pausa
* **Prioridad:** Media.
* **Acción Iniciadora:** Interacción con los botones de pausa, reanudación o parada en la barra flotante.
* **Comportamiento Esperado:** Detiene o reanuda la emisión de audio sin reiniciar la pantalla ni perder la posición de lectura.

---

### 8.5. Módulo de Gestión Documental Docente

#### RF-DOC-001: Carga e Indexación Local de Documentos PDF
* **Prioridad:** Alta.
* **Acción Iniciadora:** El docente selecciona un archivo PDF local mediante FilePicker en [lib/screens/teacher/teacher_add_document_screen.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/screens/teacher/teacher_add_document_screen.dart).
* **Comportamiento Esperado:** Valida que el archivo no supere 50 MB, guarda los metadatos en DocumentStorageService y segmenta el texto mediante DocumentIndexerService.addDocumentFromPdfBytes() agregando los fragmentos a la memoria del Historiador IA.

#### RF-DOC-002: Administración del Catálogo Documental
* **Prioridad:** Media.
* **Acción Iniciadora:** Acceso a [lib/screens/teacher/teacher_documents_screen.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/screens/teacher/teacher_documents_screen.dart).
* **Comportamiento Esperado:** Lista los documentos disponibles, permitiendo filtrar por categoría (Tratados, Ensayos, Biografías, Actas) y buscar por palabras clave.

#### RF-DOC-003: Eliminación de Documentos Locales
* **Prioridad:** Media.
* **Acción Iniciadora:** Confirmación de eliminación en el diálogo modal del docente.
* **Comportamiento Esperado:** Elimina el registro de 	eacher_documents_v1 en SharedPreferences y purga sus fragmentos asociados de la memoria del indexador RAG.

---

### 8.6. Módulo de Evaluación, Analíticas y Reportes

#### RF-EVA-001: Registro y Modificación de Calificaciones
* **Prioridad:** Alta.
* **Acción Iniciadora:** Envío del formulario de evaluación en [lib/screens/teacher/evaluation_register_screen.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/screens/teacher/evaluation_register_screen.dart).
* **Comportamiento Esperado:** Asienta la calificación en escala numérica de 0.0 a 100.0 pts, asigna el nivel de desempeño oficial de MEDUCA y persiste la lista en SharedPreferences (cademic_evaluations_v1).

#### RF-EVA-002: Cálculo Automático de Indicadores y Analíticas
* **Prioridad:** Alta.
* **Acción Iniciadora:** Apertura de la pestaña de analíticas en TeacherEvaluationsScreen.
* **Comportamiento Esperado:** Computa en memoria el promedio general del grupo, la tasa de aprobación porcentual, la distribución de estudiantes por nivel y la lista de alumnos que requieren reforzamiento académico (nota $< 71.0$).

#### RF-REP-001: Generación de Informes Oficiales en PDF
* **Prioridad:** Alta.
* **Acción Iniciadora:** El docente pulsa el botón *"Exportar a PDF"* en la vista de reportes.
* **Comportamiento Esperado:** ReportExportService.generatePdfReport() compone un documento binario .pdf vectorizado con membrete institucional de MEDUCA, tarjetas de resumen estadístico y la cuadrícula completa de notas, guardándolo en el almacenamiento de documentos del dispositivo.

#### RF-REP-002: Exportación de Hojas de Cálculo CSV Compatibles con Excel
* **Prioridad:** Alta.
* **Acción Iniciadora:** El docente pulsa el botón *"Exportar a Excel (CSV)"*.
* **Comportamiento Esperado:** Genera un archivo con extensión .csv estructurado bajo la norma RFC 4180 con codificación UTF-8 BOM (\uFEFF) y punto y coma (;) como delimitador, garantizando la apertura automática de columnas y acentos en Microsoft Excel.

---

### 8.7. Módulo de Perfil y Ajustes

#### RF-PER-001: Visualización de Expediente y Estado de Sesión
* **Prioridad:** Baja.
* **Acción Iniciadora:** Acceso a [lib/screens/profile/profile_screen.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/screens/profile/profile_screen.dart).
* **Comportamiento Esperado:** Presenta el nombre del usuario, correo, rol institucional, nivel académico y botón para cerrar la sesión activa.

---

# 9. Reglas de Negocio

A continuación se formalizan los principios rectores y restricciones de negocio que gobiernan la lógica de Panamá Histórica:

| Identificador | Nombre de la Regla | Enunciado y Restricción Técnica en el Código |
| :---: | :--- | :--- |
| **RN-001** | **Aislamiento de Privilegios por Rol (RBAC)** | Los usuarios autenticados con rol student tienen estrictamente bloqueado el acceso a las rutas docentes (/teacher/*). Cualquier intento de navegación directa redirige al panel estudiantil. |
| **RN-002** | **Umbral Mínimo de Evidencia Documental (RAG)** | En [lib/services/rag/retrieval_engine.dart:38](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/rag/retrieval_engine.dart#L38), ninguna respuesta de IA puede emitirse si la mejor coincidencia del corpus no alcanza un score BM25 mínimo de **3.2** (_defaultMinScoreThreshold = 3.2). |
| **RN-003** | **Cobertura Léxica Mínima Obligatoria** | En [lib/services/rag/retrieval_engine.dart:219](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/rag/retrieval_engine.dart#L219), si la consulta contiene 3 o más palabras clave y el mejor fragmento cubre menos del **35%** de los términos (coverageRatio < 0.35), se rechaza la coincidencia para evitar falsos positivos por palabras genéricas. |
| **RN-004** | **Política de Abstención Documental Estricta** | El Historiador IA tiene terminantemente prohibido especular, extrapolar o utilizar conocimientos generales no fundamentados en los documentos cargados. Ante falta de evidencia, emite el mensaje estándar de abstención. |
| **RN-005** | **Escala de Calificaciones Oficial MEDUCA** | Las calificaciones académicas se expresan en un rango continuo de ** .0 a 100.0 puntos**. La nota mínima de aprobación institucional es de **71.0 puntos**. |
| **RN-006** | **Clasificación Automática de Desempeño** | En [lib/models/academic_evaluation_model.dart:34-40](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/models/academic_evaluation_model.dart#L34-L40), el sistema calcula el nivel cualitativo de forma inmutable: Sobresaliente ($\ge 90.0$), Bueno (.0 - 89.9$), Regular (.0 - 79.9$) y Requiere Refuerzo ($< 71.0$). |
| **RN-007** | **Inmutabilidad de Metadatos en Exportaciones** | Los informes en PDF y CSV deben estampar irrevocablemente la fecha y hora de emisión, el nombre del docente evaluador y la institución educativa, garantizando validez probatoria. |
| **RN-008** | **Estructuración CSV bajo Norma RFC 4180** | Los reportes tabulares exportados deben incorporar la marca de orden de bytes UTF-8 BOM (\uFEFF) y utilizar el punto y coma (;) como separador de campos para garantizar su compatibilidad directa con las versiones en español de Microsoft Excel. |
| **RN-009** | **Límite de Tamaño de Archivos Documentales** | En [lib/screens/teacher/teacher_add_document_screen.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/screens/teacher/teacher_add_document_screen.dart), el sistema rechaza cualquier documento PDF cuyo tamaño exceda los **50 MB**, previniendo saturación de memoria RAM en el dispositivo móvil. |
| **RN-010** | **Validación de Credenciales Institucionales** | Para acceder a las funciones docentes mediante el formulario específico, el correo electrónico debe pertenecer a los dominios autorizados de MEDUCA (@meduca.gob.pa, @meduca.edu.pa) o figurar en el registro local de profesores preautorizados. |
| **RN-011** | **Volatilidad de la Indexación Dinámica** | Se establece como limitación de negocio actual que los fragmentos de texto derivados de nuevos documentos cargados por el docente residen únicamente en la memoria de la sesión y no se serializan a disco, requiriendo reindexación tras reiniciar la app. |
| **RN-012** | **Precedencia de Fallback Offline de IA** | Ante la indisponibilidad de conexión a Internet, ausencia de credenciales de API o demoras superiores a 10 segundos, el sistema debe recurrir automáticamente al generador pedagógico local determinista sin interrumpir la experiencia del estudiante. |

---

# 10. Requerimientos de Interfaces Externas

### 10.1. Interfaces de Usuario (GUI)
* **Filosofía de Diseño:** Implementación basada en **Material Design 3**, optimizada para pantallas táctiles de dispositivos móviles en orientaciones vertical y horizontal.
* **Paleta Cromática Institucional Centralizada ([lib/app/theme.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/app/theme.dart)):**
  * *Azul Profundo del Logo:* #002B59 (Color primario absoluto; denota solemnidad y rigor académico).
  * *Oro y Ámbar Histórico:* #C89018 (Acento secundario; prestigio institucional y llamadas a la acción).
  * *Rojo Patrio:* #D32F2F (Acento dinámico; representa la gesta heroica del 9 de enero y alertas).
  * *Arena y Superficies:* #F7F4EE y #FFFFFF (Fondos de lectura con alto contraste para evitar fatiga visual).
* **Navegación e Interacción:** Menú de navegación inferior persistente (BottomNavBar) con transiciones suaves, barras flotantes superpuestas para control de audio (TTSFloatingBar) y cuadros de diálogo modales con validaciones en tiempo real.

### 10.2. Interfaces de Hardware
* **Dispositivos Móviles Compatibles:** Teléfonos inteligentes y tabletas con arquitectura ARM (32 y 64 bits) y procesadores x86_64.
* **Pantalla y Densidad:** Soporte responsivo para pantallas táctiles desde 5.0 pulgadas en adelante, con resoluciones desde HD (720p) hasta FHD+ (1080p / 1440p).
* **Salida de Audio:** Soporte para altavoces integrados, auriculares con conexión analógica (Jack 3.5 mm) y auriculares inalámbricos Bluetooth mediante los controladores nativos del sistema operativo.
* **Almacenamiento Físico:** Requiere un mínimo de 150 MB de memoria flash interna disponible para la instalación del APK, almacenamiento de base documental y exportación de informes PDF/CSV.

### 10.3. Interfaces de Software
* **Sistema Operativo Base:** Android 7.0 (API 24) en adelante, verificado hasta Android 16 (API 36).
* **Flutter Engine y Plugins Nativos:**
  * lutter_pdfview (v1.3.2): Interfaz con el visor nativo de Android basado en PdfiumAndroid.
  * lutter_tts (v4.2.0): Interfaz con el motor nativo TextToSpeech de Android (Google TTS / Samsung TTS).
  * syncfusion_flutter_pdf (v35.1.41): Motor gráfico para composición y maquetación de documentos PDF vectorizados.
  * shared_preferences (v2.2.2): Interfaz JNI/NDK para lectura y escritura síncrona en SharedPreferences de Android.
  * ile_picker (v13.3.2): Interfaz con el Storage Access Framework (SAF) de Android para selección de archivos.

### 10.4. Interfaces de Comunicación
* **Protocolo de Transporte:** HTTPS (Hypertext Transfer Protocol Secure) sobre TLS 1.3 para peticiones externas opcionales.
* **Integración con Gemini API:** Endpoint REST https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent, utilizando JSON codificado en UTF-8 como formato de intercambio con autenticación por Bearer Token en encabezado HTTP.
* **I/O Local:** Transferencias de flujo de datos asíncronas entre la aplicación y el almacenamiento privado local (getApplicationDocumentsDirectory()) sin exposición pública no controlada.

---

# 11. Requerimientos No Funcionales (RNF)

| Identificador | Categoría | Requisito No Funcional | Criterio de Medición / Aceptación |
| :---: | :--- | :--- | :--- |
| **RNF-001** | **Rendimiento (Propuesto)** | El motor de búsqueda RAG local debe procesar la consulta y retornar la respuesta pedagógica en un tiempo inferior a **1.5 segundos** en dispositivos con 3 GB de RAM o superior (Meta de desempeño). | Tiempo cronometrado en dispositivo objetivo (Requisito propuesto pendiente de profiling). |
| **RNF-002** | **Seguridad de Datos** | La aplicación debe proteger los datos personales de estudiantes y docentes de acuerdo con la **Ley 81 de 2019** de la República de Panamá. No debe transmitir datos de calificaciones a servidores externos no autorizados. | Almacenamiento local restringido al sandbox de la aplicación en Android. |
| **RNF-003** | **Usabilidad** | La interfaz debe presentar una curva de aprendizaje intuitiva para adolescentes de 15 a 17 años, permitiendo iniciar una lectura o consultar al Historiador IA en menos de **3 toques** desde la pantalla principal. | Validación heurística de usabilidad en pruebas con usuarios. |
| **RNF-004** | **Accesibilidad (Propuesto)** | La aplicación se diseñará siguiendo las directrices de accesibilidad digital inspiradas en **WCAG 2.1 nivel AA**, ofreciendo contrastes cromáticos superiores a 4.5:1 y narración por voz completa (Meta de diseño). | Revisión de contrastes y legibilidad tipográfica (Pendiente de certificación formal). |
| **RNF-005** | **Confiabilidad** | El software debe garantizar la operatividad de los contenidos históricos base y el motor RAG local en un entorno **100% desconectado de Internet** (*offline-first*). | Verificación de ejecución con modo avión activo en el dispositivo. |
| **RNF-006** | **Mantenibilidad** | El código fuente debe estructurarse conforme a una arquitectura modular en capas (screens/, services/, models/, widgets/), obteniendo cero advertencias en lutter analyze. | Inspección con linter oficial (lutter_lints). Cumplimiento verificado (0 issues). |
| **RNF-007** | **Compatibilidad** | La aplicación debe ser compatible con versiones de Android desde API 24 (Android 7.0) hasta API 36 (Android 16), ejecutándose sobre arquitecturas rm64-v8a, rmeabi-v7a y x86_64. | Binarios nativos verificados dentro del APK generado. |
| **RNF-008** | **Integridad Transaccional** | Las operaciones de guardado de evaluaciones deben prevenir inconsistencias de concurrencia y no dejar la lista en memoria corrupta si falla la escritura en disco. | Resolución requerida para el defecto detectado en prueba 15 de evaluaciones. |
| **RNF-009** | **Robustez de Fallback** | Ante fallos de red hacia APIs externas, el sistema debe efectuar la conmutación al generador pedagógico local en menos de **500 milisegundos** tras expirar el timeout. | Manejo transparente en bloque catch (_) de AIService. |
| **RNF-010** | **Capacidad de Almacenamiento** | El tamaño total del paquete de distribución compilado en modo lanzamiento (APK Release) no debe exceder los **60 MB**, incluyendo el corpus documental pre-indexado. | Tamaño de APK optimizado con split por ABI. |

---

# 12. Otros Requerimientos

### 12.1. Requisitos Legales y Regulatorios (Ley 81 de 2019 de Panamá)
El diseño del software se alinea con los principios establecidos en la **Ley 81 de 26 de marzo de 2019 sobre Protección de Datos Personales de la República de Panamá**:
* **Principio de Licitud y Finalidad:** Los datos recabados (nombres, correos educativos, calificaciones) se utilizan exclusivamente para fines pedagógicos y académicos dentro del marco del proceso educativo oficial.
* **Tratamiento de Datos de Menores:** Al estar orientado a estudiantes de 11° grado (la mayoría menores de edad), el sistema no recopila información sensible, geolocalización, números de tarjeta de crédito ni datos biométricos.
* **Seguridad y Confidencialidad:** La información de progreso y calificaciones se mantiene en el almacenamiento privado del dispositivo móvil y no se cede ni comercializa con terceros.

### 12.2. Requisitos de Preservación y Fidelidad Historiográfica
* Los textos, extractos y contenidos informativos del 9 de enero de 1964 deben mantener una estricta fidelidad con la investigación documental oficial de Wendy Tribaldos (*"El 9 de enero de 1964: lo que no me contaron"*), conservando las fuentes, citas y referencias testimoniales sin alteraciones editoriales no autorizadas.

---

# 13. Posicionamiento

### 13.1. Oportunidad de Negocio / Impacto Educativo
En el marco de la modernización curricular impulsada por el Ministerio de Educación (MEDUCA), existe una marcada necesidad de dotar a las escuelas oficiales y particulares de herramientas pedagógicas digitales que aprovechen los dispositivos móviles de los estudiantes para el aprendizaje de las ciencias sociales, superando la brecha de recursos didácticos interactivos de historia nacional.

### 13.2. Sentencia que Define el Problema
* **El problema de:** La desmotivación estudiantil, el acceso limitado a fuentes documentales primarias y la dependencia de textos impresos estáticos en la enseñanza de la historia de Panamá.
* **Afecta a:** Estudiantes de undécimo grado, profesores de ciencias sociales y directivos de centros educativos de educación media.
* **Cuyo impacto es:** Bajo rendimiento académico, memorización superficial de fechas cívicas sin pensamiento crítico, desinformación histórica por fuentes no verificadas en Internet y sobrecarga administrativa en la gestión docente.
* **Una solución exitosa sería:** Una aplicación móvil educativa interactiva que ofrezca contenidos históricos fidedignos, lectura asistida por voz, un asistente de IA basado en evidencias documentales verificables y un sistema ágil de evaluación docente con exportación oficial.

### 13.3. Sentencia que Define la Posición del Producto
* **Para:** Estudiantes de 11° grado y profesores de Historia de Panamá.
* **Que:** Buscan una experiencia de aprendizaje interactiva, rigurosa y accesible sin dependencia de conexiones permanentes a Internet.
* **Panamá Histórica:** Es una aplicación móvil nativa con asistente pedagógico inteligente (Historiador IA con RAG).
* **Que:** Provee acceso a documentos históricos en PDF, galería fotográfica testimonial, narración por voz y respuestas basadas exclusivamente en fuentes autorizadas sin alucinaciones.
* **A diferencia de:** Asistentes de IA generativa comerciales genéricos (como ChatGPT o Gemini Web) o libros de texto tradicionales en papel.
* **Nuestro producto:** Garantiza veracidad historiográfica mediante citas exactas de página y sección, opera localmente sin costo de suscripción y provee al profesor herramientas integradas de evaluación, analíticas y reportes oficiales.

---

# 14. Descripción de Stakeholders y Usuarios

### 14.1. Resumen de Stakeholders (Interesados en el Proyecto)

| Stakeholder / Rol Institucional | Representante / Tipo | Interés Principal en el Proyecto |
| :--- | :--- | :--- |
| **Autor y Desarrollador** | Daniel Ubarte (Estudiante UTP) | Diseño de arquitectura, implementación de software, pruebas y sustentación académica de grado. |
| **Facultad y Cátedra Evaluadora** | Prof. C. Pinzón (Docente UTP) | Verificación del cumplimiento metodológico de la asignatura Ingeniería de Software II y rúbrica de calidad. |
| **Beneficiario Curricular Potencial** | Ministerio de Educación (MEDUCA) | Modernización de las herramientas pedagógicas para el currículo de Historia de Panamá de 11° grado. |
| **Comunidad Docente Escolar** | Profesores de Historia de Colegios Oficiales | Disponer de una plataforma ágil para asignar lecturas, calificar actividades y generar actas de notas. |
| **Comunidad Estudiantil** | Alumnos de Educación Media | Contar con una aplicación móvil interactiva, confiable y accesible para preparar sus lecciones de historia. |

### 14.2. Resumen de Usuarios Finales
* **Estudiantes:** Usuarios finales primarios que consumen el contenido, interactúan con el Historiador IA y realizan lecturas guiadas.
* **Docentes:** Usuarios finales especializados que alimentan la biblioteca documental, supervisan el progreso, registran notas y generan los reportes oficiales.

### 14.3. Entorno de Usuario
* **Ámbito de Uso:** Salones de clases en colegios secundarios oficiales y particulares de la República de Panamá, bibliotecas escolares y hogares de los estudiantes.
* **Infraestructura de Conectividad:** Redes Wi-Fi escolares de capacidad intermitente o planes de datos móviles limitados; el software opera primordialmente en modo *offline-first* para mitigar esta limitante.

### 14.4. Perfil de los Stakeholders

| Stakeholder | Responsabilidades Clave | Criterio de Éxito Principal |
| :--- | :--- | :--- |
| **Universidad Tecnológica de Panamá** | Proveer el marco académico, metodológico y formativo de ingeniería. | Entrega de un software funcional, documentado rigurosamente bajo el estándar de la plantilla institucional. |
| **Docente Titular (UTP)** | Guiar la auditoría estática, evaluar los modelos arquitectónicos y convalidar requerimientos. | Coherencia formal entre los 29 apartados, el código fuente en Flutter y los resultados de pruebas. |
| **MEDUCA (Interesado Potencial)** | Validar la fidelidad del contenido respecto al programa oficial de Ciencias Sociales de 11°. | Adherencia a las fuentes documentales patrias y adecuación al nivel escolar. |

### 14.5. Representante del Área Técnica y Sistemas de Información
* **Responsable Técnico:** Daniel Ubarte (Estudiante de Licenciatura en Ingeniería de Software, UTP).
* **Alcance Técnico:** Mantenimiento de la base de código en Flutter/Dart, compilación de APKs, ejecución de pruebas de caja blanca y documentación de la arquitectura de análisis y diseño.

### 14.6. Perfiles de Usuario (Personas)

#### Persona 1: Estudiante de Undécimo Grado ("Carlos Mendoza")
* **Edad:** 16 años.
* **Ocupación:** Estudiante de Bachillerato en Ciencias en el Instituto Nacional de Panamá.
* **Objetivos:** Preparar su comprobación de lectura sobre el 9 de enero de 1964 sin tener que transcribir de copias impresas; resolver dudas puntuales de historia mediante preguntas directas en su celular.
* **Frustraciones:** Dificultad para encontrar fuentes históricas verificadas en Internet; pérdida de tiempo buscando en PDFs extensos sin buscador inteligente.
* **Uso del Software:** Abre la app diariamente para leer los fragmentos asignados, escucha la narración por voz de camino al colegio y consulta al Historiador IA para preparar sus exámenes.

#### Persona 2: Docente de Historia de Panamá ("Prof. Alejandro Méndez")
* **Edad:** 45 años.
* **Ocupación:** Profesor de Ciencias Sociales de Educación Media (Colegio Secundario Oficial).
* **Objetivos:** Incorporar nuevas fuentes documentales a sus clases; registrar calificaciones de forma inmediata en el aula y emitir el informe oficial de notas sin cálculos manuales de promedios.
* **Frustraciones:** Pérdida de horas laborales pasando calificaciones en papel a tablas de Excel; falta de herramientas para saber con exactitud cuáles estudiantes requieren apoyo pedagógico.
* **Uso del Software:** Accede semanalmente desde su tableta o móvil para revisar el avance del grupo, asentar calificaciones de comprobaciones de lectura y generar el reporte en PDF y CSV para entregarlo a la dirección del plantel.

---

# 15. Descripción Global del Producto (Perspectiva y Costos)

### 15.1. Perspectiva del Producto
Panamá Histórica se posiciona como una aplicación móvil autónoma (*stand-alone*) dentro del ecosistema educativo nacional. Aunque en su versión actual opera con almacenamiento local desacoplado, su arquitectura cliente en Flutter está diseñada para integrarse en etapas posteriores con los sistemas de gestión escolar del Ministerio de Educación (MEDUCA) mediante APIs REST estandarizadas.

### 15.2. Resumen de Características Técnicas
* **Arquitectura de Software:** Arquitectura limpia modular en capas (Presentación, Control/Servicios, Dominio/Modelos y Recursos Locales).
* **Procesamiento de Lenguaje Natural:** Motor RAG híbrido determinista con algoritmo BM25 local, segmentación en chunks de 800 caracteres y citas de fuentes historiográficas.
* **Procesamiento Documental:** Extracción de texto y visualización nativa de archivos PDF mediante PdfTextExtractor y lutter_pdfview.
* **Accesibilidad Auditiva:** Integración nativa con síntesis de voz en español (lutter_tts) desacoplada en barra flotante.
* **Reportería Oficial:** Composición vectorial de documentos PDF institucionales y hojas de cálculo CSV bajo la norma RFC 4180.

### 15.3. Suposiciones y Dependencias
* **Disponibilidad de Dispositivo:** Se asume que el estudiante o docente cuenta con un dispositivo móvil con Android 7.0 (API 24) o superior y al menos 2 GB de memoria RAM.
* **Motor de Voz del Sistema Operativo:** Se asume que el dispositivo cuenta con el motor de síntesis de voz de Google o equivalente instalado con el paquete de idioma español descargado para la operatividad de TTS.
* **Dependencias de Librerías Externas:** El funcionamiento del aplicativo depende de los paquetes oficiales de Flutter declarados en pubspec.yaml (shared_preferences, lutter_pdfview, lutter_tts, syncfusion_flutter_pdf, path_provider, ile_picker).

### 15.4. Análisis de Costo y Precio

Para garantizar la honestidad técnica, se desglosan los costos reales conocidos diferenciándolos de los rubros pendientes de cotización formal:

| Rubro Presupuestario | Estado del Costo | Detalle Técnico y Fuente Oficial |
| :--- | :---: | :--- |
| **Licenciamiento de Software Base** | **$0.00 USD** | Flutter Framework y Dart SDK bajo licencias libres de código abierto (BSD-3). Paquetes comunitarios MIT/BSD sin costo de regalías. |
| **Licenciamiento de Syncfusion PDF** | **$0.00 USD (Comunitario)** | Sujeto a Syncfusion Community License para instituciones académicas u organizaciones con ingresos menores a \ USD (Fuente: *Syncfusion License Terms*, nov. 2026). |
| **Registro de Publicación en Google Play** | **$25.00 USD (Único)** | Tarifa única obligatoria para habilitar la cuenta de desarrollador de Google Play Console (Fuente: *Google Play Console Agreement*, verificado en 2026). |
| **Registro en Apple Developer (Opcional iOS)** | **$99.00 USD / año** | Requerido únicamente si la institución decide compilar y distribuir en la App Store para dispositivos iPhone/iPad (Fuente: *Apple Developer Support*, 2026). |
| **Consumo de Gemini API (Nube)** | **Pendiente de Cotización** | Actualmente opera en el Free Tier de prueba. En un despliegue masivo con miles de alumnos concurrentes, se cotizará por millón de tokens procesados en Google Cloud Platform. |
| **Servidor Central de Sincronización** | **Pendiente de Cotización** | Requiere estimación formal de hosting VPS o infraestructura cloud (ej. AWS / GCP / Servidores de MEDUCA) para alojar la base de datos central y backend REST. |
| **Mantenimiento y Soporte de Software** | **Pendiente de Estimación** | Horas-hombre de ingeniería requeridas para resolver los 27 defectos de concurrencia identificados en las pruebas de caja blanca y dar soporte a nuevas versiones de Android. |

---

# 16. Descripción Global del Producto (Características Principales)

### 16.1. Característica Principal 1: Asistente Pedagógico Documental "Historiador IA" con RAG
El Historiador IA constituye el núcleo de innovación didáctica de la aplicación. A diferencia de los chatbots convencionales de inteligencia artificial generativa que responden a partir de conocimientos abiertos en la web con alto riesgo de imprecisión cronológica o alucinación, el Historiador IA implementa una arquitectura **RAG determinista**:
1. **Corpus Autorizado:** Opera sobre fragmentos documentales indexados procedentes de investigaciones primarias de la historia patria panameña.
2. **Evaluación de Umbrales:** Exige una puntuación BM25 mínima de 3.2 y un ratio de cobertura léxica de al menos  .35. Si una pregunta no se sustenta en los textos (ej. *"¿Qué ocurrió en la Batalla de Waterloo?"*), el sistema se abstiene de responder.
3. **Citas y Trazabilidad:** Cada respuesta afirmativa incluye tarjetas de referencia que señalan explícitamente el documento fuente, la sección histórica, el número de página y el extracto testimonial de respaldo.

### 16.2. Característica Principal 2: Sistema de Gestión Pedagógica, Evaluación y Reportería Docente
Provee al profesor de Historia de Panamá un entorno móvil integrado para administrar el proceso formativo de sus grupos:
* **Administración de Documentos:** Permite incorporar documentos PDF complementarios desde el teléfono o tableta del profesor, los cuales se procesan y fragmentan en tiempo real para enriquecer el conocimiento del Historiador IA.
* **Registro de Calificaciones:** Formulario modal para registrar evaluaciones con escala oficial (0-100 pts) y asignación automática del nivel de desempeño oficial de MEDUCA.
* **Exportación Oficial:** Generación instantánea de actas académicas en formato PDF vectorizado (con membrete institucional y métricas de aprobación) y hojas de cálculo CSV estructuradas bajo la norma RFC 4180 compatibles con Microsoft Excel.

#### 16.2.1. Subcaracterística: Motor de Analíticas Académicas y Detección de Alumnos en Riesgo
Algoritmo en memoria implementado en EvaluationStorageService que computa el promedio grupal, la desviación estándar, la tasa de aprobación porcentual y compila un reporte pedagógico cualitativo que lista automáticamente a los estudiantes que requieren reforzamiento académico inmediato (calificación inferior a 71.0 puntos).

---

# 17. Restricciones

| Categoría | Restricción Técnica / Operativa | Justificación y Evidencia en el Código |
| :--- | :--- | :--- |
| **Exclusión de Realidad Aumentada** | **No se permite Realidad Aumentada (AR).** | Restricción obligatoria de diseño: no se incorporan librerías como Unity, Vuforia, ARCore ni AR Foundation en pubspec.yaml. |
| **Persistencia Actual en SharedPreferences** | Almacenamiento no relacional basado en clave-valor. | Toda la persistencia local opera sobre archivos XML privados de Android mediante JSON serializado. No existe un motor SQL transaccional activo en esta versión. |
| **Volatilidad de Indexación Dinámica** | Fragmentos dinámicos solo en memoria RAM. | Los fragmentos generados al cargar un nuevo PDF no se serializan a disco; se pierden al cerrar la aplicación y requieren reindexación. |
| **Directorio Semilla de Alumnos** | Directorio docente opera sobre 5 registros estáticos. | La clase StudentTrackingService inicializa una lista fija en memoria sin sincronización con sistemas de matrícula escolar. |
| **Límite de Memoria y Archivos** | PDFs limitados a un tamaño máximo de 50 MB. | Previene excepciones de memoria (*OutOfMemoryError*) durante la extracción de texto en dispositivos móviles con recursos limitados. |
| **Conectividad y Red** | Funcionamiento autónomo *offline-first*. | Todas las funcionalidades centrales deben operar sin exigir plan de datos móviles o conexión a Internet. |

---

# 18. Precedencia y Prioridad

La priorización de los módulos y requerimientos del sistema se estructura mediante la metodología formal **MoSCoW**:

| Nivel de Prioridad (MoSCoW) | Requerimientos / Módulos Comprendidos | Justificación de Precedencia Técnica |
| :--- | :--- | :--- |
| **MUST HAVE (Obligatorio para la versión 1.0)** | • Autenticación local y roles (RF-AUT-001, 003).<br>• Lector nativo de PDF y contenido de 1964 (RF-HIS-001, 002).<br>• Asistente Historiador IA con RAG local y abstención (RF-IA-001 a 004).<br>• Síntesis de voz básica (RF-TTS-001).<br>• Registro de notas y exportación a PDF y CSV (RF-EVA-001, RF-REP-001, 002). | Funcionalidades troncales sin las cuales el producto no cumple su cometido educativo ni administrativo esencial. |
| **SHOULD HAVE (Altamente deseable)** | • Analíticas grupales y alertas pedagógicas (RF-EVA-002, RF-REP-003).<br>• Visor modal de imágenes testimoniales (RF-HIS-003).<br>• Carga e indexación local de nuevos PDFs docentes (RF-DOC-001, 002).<br>• Barra flotante de control TTS (RF-TTS-002). | Componentes implementados que enriquecen sustancialmente la experiencia pedagógica y la usabilidad del docente. |
| **COULD HAVE (Deseable para versión 1.5)** | • Integración con Gemini API en la nube (con fallback robusto).<br>• Persistencia a disco de fragmentos dinámicos indexados.<br>• Módulo de seguimiento de progreso con control de concurrencia (OCC). | Mejoras arquitectónicas que optimizan la calidad del software pero cuya ausencia no bloquea el funcionamiento local. |
| **WON'T HAVE (Descartado para esta versión)** | • Módulos curriculares adicionales (Prehispánica, Colonial).<br>• Sincronización multi-dispositivo en servidor cloud.<br>• Motor de base de datos relacional integrado (SQL).<br>• Realidad Aumentada (AR) (descartada permanentemente). | Funcionalidades de gran escala planificadas como propuestas de evolución futura o excluidas formalmente. |

---

# 19. Otros Requisitos del Producto y Cuadros Consolidados

### 19.1. Estándares Aplicables
* **Dart Style Guide:** Guía oficial de convenciones de nomenclatura (PascalCase, camelCase, snake_case) y formateo de 2 espacios.
* **Material Design 3 (M3):** Directrices de diseño visual, componentes y accesibilidad cromática de Google.
* **RFC 4180:** Estándar técnico internacional para la interoperabilidad de archivos de valores separados por comas (CSV).
* **Ley 81 de 2019 de Panamá:** Marco normativo de protección de datos personales.

### 19.2. Requisitos de Sistema (Hardware Mínimo y Recomendado)
* **Requisitos Mínimos:** Procesador Quad-Core 1.5 GHz, 2 GB de memoria RAM, 150 MB de almacenamiento interno disponible, pantalla de 5.0" HD (720x1280), Android 7.0 (API 24).
* **Requisitos Recomendados:** Procesador Octa-Core 2.0 GHz (ARM64), 4 GB de memoria RAM, 500 MB de almacenamiento disponible, pantalla de 6.0" FHD+ (1080x2400), Android 12 a 16.

### 19.3. Requisitos de Desempeño
* Tiempo de arranque inicial de la aplicación (*Cold Start*) inferior a 2.5 segundos.
* Tiempo de búsqueda y recuperación en RAG local inferior a 1.5 segundos sobre corpus de hasta 500 fragmentos.
* Consumo de memoria RAM en ejecución estándar inferior a 180 MB.

### 19.4. Requisitos de Entorno
* Ejecución compatible con entornos de red restringidos (redes escolares con cortafuegos o sin acceso a Internet).
* Tolerancia a cambios de orientación de pantalla y suspensión en segundo plano por gestión energética del sistema operativo.

---

### 19.5. Cuadros Consolidados de Requerimientos y Reglas

#### CUADRO CONSOLIDADO: Requerimientos Funcionales (RF)

| ID Requerimiento | Nombre del Requerimiento Funcional | Módulo Asociado | Prioridad | Estado Técnico en Código |
| :---: | :--- | :--- | :---: | :---: |
| **RF-AUT-001** | Inicio de sesión con validación de roles | Autenticación | Alta | **Implementado** |
| **RF-AUT-002** | Registro de nuevos estudiantes | Autenticación | Media | **Implementado** |
| **RF-AUT-003** | Persistencia de sesión de usuario en disco | Autenticación | Alta | **Implementado** |
| **RF-HIS-001** | Exploración cronológica de hechos de 1964 | Contenido Histórico | Alta | **Implementado** |
| **RF-HIS-002** | Visualización nativa de documentos PDF | Contenido Histórico | Alta | **Implementado** |
| **RF-HIS-003** | Galería modal de fotografías testimoniales | Contenido Histórico | Media | **Implementado** |
| **RF-TTS-001** | Narración por síntesis de voz en español | Accesibilidad | Alta | **Implementado** |
| **RF-TTS-002** | Controles flotantes de reproducción/pausa TTS | Accesibilidad | Media | **Implementado** |
| **RF-IA-001** | Consulta interactiva al Historiador IA | Historiador IA | Alta | **Implementado** |
| **RF-IA-002** | Recuperación semántica BM25 en corpus local | Historiador IA | Alta | **Implementado** |
| **RF-IA-003** | Política de abstención estricta ante falta de evidencia | Historiador IA | Crítica | **Implementado** |
| **RF-IA-004** | Síntesis pedagógica de respuestas con citas | Historiador IA | Alta | **Implementado** |
| **RF-DOC-001** | Carga e indexación local de documentos PDF | Gestión Documental | Alta | **Parcial (Indexación Volátil)** |
| **RF-DOC-002** | Consulta y filtrado de biblioteca docente | Gestión Documental | Media | **Implementado** |
| **RF-DOC-003** | Eliminación de documentos locales | Gestión Documental | Media | **Implementado** |
| **RF-EVA-001** | Registro y edición de calificaciones (0-100 pts) | Evaluaciones | Alta | **Implementado** |
| **RF-EVA-002** | Cálculo automático de indicadores y analíticas | Evaluaciones | Alta | **Implementado** |
| **RF-EVA-003** | Directorio y expediente de estudiantes | Seguimiento | Media | **Parcial (Semilla en RAM)** |
| **RF-REP-001** | Generación de informes oficiales en PDF | Reportes | Alta | **Implementado** |
| **RF-REP-002** | Exportación de hojas de cálculo CSV (RFC 4180) | Reportes | Alta | **Implementado** |
| **RF-PER-001** | Visualización de expediente y perfil de usuario | Perfil y Ajustes | Baja | **Implementado** |
| **RF-PER-002** | Configuración de preferencias y velocidad de voz | Perfil y Ajustes | Baja | **Parcial (Estado Efímero)** |

---

#### CUADRO CONSOLIDADO: Requerimientos No Funcionales (RNF)

| ID RNF | Categoría | Descripción Técnica | Criterio de Medición | Estado / Observación |
| :---: | :--- | :--- | :--- | :--- |
| **RNF-001** | Rendimiento | Respuesta de RAG local en $< 1.5$ s en hardware estándar. | Tiempo de ejecución cronometrado. | Requisito propuesto (Pendiente profiling). |
| **RNF-002** | Seguridad | Cumplimiento de la Ley 81 de 2019 de Protección de Datos de Panamá. | Aislamiento local en sandbox Android. | Conforme en almacenamiento local. |
| **RNF-003** | Usabilidad | Acceso a lecturas y chat RAG en menos de 3 toques desde el home. | Pruebas de recorrido de interfaz. | Conforme por diseño responsivo. |
| **RNF-004** | Accesibilidad | Criterios de accesibilidad inspirados en WCAG 2.1 AA (contrastes y TTS). | Contraste de color $> 4.5:1$ y audio. | Requisito propuesto (Diseño aplicado). |
| **RNF-005** | Confiabilidad | Operatividad de contenidos base y RAG en modo 100% desconectado. | Verificación en modo avión. | Conforme en ejecución offline. |
| **RNF-006** | Mantenibilidad | Arquitectura en capas limpia con 0 advertencias en análisis estático. | Salida de lutter analyze. | Conforme verificado (0 issues en 3.3s). |
| **RNF-007** | Compatibilidad | Soporte Android API 24 a 36 en arquitecturas arm64, arm32 y x86_64. | Verificación de binarios en APK. | Conforme verificado en pp-debug.apk. |
| **RNF-008** | Integridad | Prevención de inconsistencias de concurrencia y Lost Updates. | Aprobación de pruebas de caja blanca. | No conforme (Fallo en pruebas 13 y 15). |
| **RNF-009** | Robustez | Conmutación automática a generador local ante fallos de red en $< 500$ ms. | Manejo de excepciones en catch (_). | Conforme verificado en AIService. |
| **RNF-010** | Capacidad | Tamaño de paquete APK de lanzamiento inferior a 60 MB. | Medición de binario compilado. | Conforme en compilación nativa. |

---

#### CUADRO CONSOLIDADO: Reglas de Negocio (RN)

| ID Regla | Nombre de la Regla de Negocio | Condición Lógica / Restricción Aplicada | Ubicación en Código |
| :---: | :--- | :--- | :--- |
| **RN-001** | Aislamiento de Privilegios RBAC | Bloqueo estricto de rutas /teacher/* para rol estudiante. | [routes.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/app/routes.dart) |
| **RN-002** | Umbral Mínimo BM25 RAG | Requerir puntuación de corte $\ge 3.2$ para emitir respuesta. | [retrieval_engine.dart:38](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/rag/retrieval_engine.dart#L38) |
| **RN-003** | Cobertura Léxica Mínima RAG | Requerir coincidencia de al menos 35% de términos de la pregunta. | [retrieval_engine.dart:219](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/rag/retrieval_engine.dart#L219) |
| **RN-004** | Política de Abstención Documental | Retornar mensaje oficial de abstención si no hay evidencia fidedigna. | [rag_response_generator.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/rag/rag_response_generator.dart) |
| **RN-005** | Escala Calificaciones MEDUCA | Calificaciones en rango 0.0 a 100.0 pts. Nota de pase $\ge 71.0$. | [academic_evaluation_model.dart:30](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/models/academic_evaluation_model.dart#L30) |
| **RN-006** | Clasificación de Desempeño | Sobresaliente ($\ge 90$), Bueno (-89$), Regular (-79$), Refuerzo ($< 71$). | [academic_evaluation_model.dart:34](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/models/academic_evaluation_model.dart#L34) |
| **RN-007** | Inmutabilidad de Metadatos | Estampar fecha, docente e institución en reportes generados. | [report_export_service.dart:65](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/report_export_service.dart#L65) |
| **RN-008** | Formato CSV RFC 4180 | Estructuración con delimitador ; y marca UTF-8 BOM (\uFEFF). | [report_export_service.dart:166](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/report_export_service.dart#L166) |
| **RN-009** | Límite de Tamaño Documental | Rechazar carga de archivos PDF mayores a 50 MB en la interfaz. | [teacher_add_document_screen.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/screens/teacher/teacher_add_document_screen.dart) |
| **RN-010** | Validación Correo Institucional | Exigir dominio @meduca.gob.pa o registro local para acceso docente. | [auth_service.dart:189](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/auth_service.dart#L189) |
| **RN-011** | Volatilidad de Indexación | Notificar que los fragmentos de nuevos PDFs residen solo en memoria. | [document_indexer_service.dart:14](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/rag/document_indexer_service.dart#L14) |
| **RN-012** | Precedencia de Fallback Offline | Conmutar automáticamente a generador local si la API externa falla. | [ai_service.dart:185](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/ai_service.dart#L185) |

---

# 20. Modelo de Casos de Uso

### 20.1. Definición de Actores
En conformidad estricta con los estándares de ingeniería de software y el código fuente (UserRole), los actores del sistema son entidades externas reales:
1. **Estudiante:** Actor humano primario que accede a las lecturas históricas, visualiza documentos PDF, reproduce audio TTS, consulta al Historiador IA y monitorea su avance.
2. **Docente:** Actor humano primario que administra la biblioteca documental, registra y edita calificaciones, evalúa las analíticas de desempeño y genera reportes oficiales.

*(Nota metodológica: El rol Administrador y el Sistema Local se excluyen de la diagramación de casos de uso por no constituir actores externos implementados en la aplicación móvil actual)*.

### 20.2. Diagrama de Actores

`mermaid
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
`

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

`mermaid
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
`

---

# 21. Modelo de Arquitectura de Análisis

### 21.1. Diagrama de Arquitectura de Análisis (Frontera - Control - Entidad / BCE)

`mermaid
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
`

### 21.2. Clases de Análisis Identificadas
* **Clases Frontera (Boundary):** Vistas y pantallas que interactúan con el usuario (LoginScreen, HomeScreen, ContemporaneaContent, HistorianScreen, TeacherEvaluationsScreen, TeacherAddDocumentScreen).
* **Clases Control:** Controladores de lógica de negocio y mediadores de persistencia (AuthService, AIService, RetrievalEngine, EvaluationStorageService, DocumentStorageService, ReportExportService, TTSService).
* **Clases Entidad:** Objetos de dominio que encapsulan el estado de negocio (UserModel, EducationalDocumentModel, AcademicEvaluationModel, DocumentChunk, ChatMessageModel, StudentTrackingModel).

### 21.3. Diagramas de Interacción de Análisis

#### 21.3.1. Diagrama de Secuencia 1: Consulta al Historiador IA (Flujo RAG Local)

`mermaid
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
`

#### 21.3.2. Diagrama de Secuencia 2: Registro y Exportación de Calificaciones

`mermaid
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
`

---

# 22. Modelo de Base de Datos

### 22.1. Modelo Conceptual (Diagrama Entidad-Relación Propuesto)

`mermaid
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
`

### 22.2. Modelo Lógico Relacional (Esquema en 3FN)
* **ROLES** (id_rol [PK], 
ombre_rol [UK], descripcion).
* **USUARIOS** (id_usuario [PK], 
ombre_completo, correo_electronico [UK], id_rol [FK $\rightarrow$ ROLES.id_rol], grado_academico, institucion_educativa, echa_creacion).
* **MODULOS_HISTORICOS** (id_modulo [PK], codigo_modulo [UK], 	itulo_modulo, periodo_historico, descripcion_curricular).
* **DOCUMENTOS_EDUCATIVOS** (id_documento [PK], id_docente_propietario [FK $\rightarrow$ USUARIOS.id_usuario], 	itulo_documento, categoria, uta_almacenamiento_local, nio_historico, es_documento_base, echa_publicacion).
* **FRAGMENTOS_RAG** (id_fragmento [PK], id_documento [FK $\rightarrow$ DOCUMENTOS_EDUCATIVOS.id_documento], 
umero_pagina, identificador_seccion, 	exto_fragmento).
* **EVALUACIONES_ACADEMICAS** (id_evaluacion [PK], id_estudiante [FK $\rightarrow$ USUARIOS.id_usuario], id_docente [FK $\rightarrow$ USUARIOS.id_usuario], id_modulo [FK $\rightarrow$ MODULOS_HISTORICOS.id_modulo], 
ombre_actividad, puntaje_numerico, 
ivel_desempeno, observaciones_pedagogicas, echa_registro).
* **PROGRESO_ESTUDIANTIL** (id_progreso [PK], id_estudiante [FK $\rightarrow$ USUARIOS.id_usuario], id_modulo [FK $\rightarrow$ MODULOS_HISTORICOS.id_modulo], porcentaje_lectura, ultima_pagina_leida, echa_actualizacion).

### 22.3. Modelo Físico SQL Propuesto (DDL Estándar)

`sql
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
`

### 22.4. Comparativa Técnica: Persistencia Actual vs. Modelo Relacional Propuesto

| Criterio de Comparación | Implementación Actual (SharedPreferences + JSON) | Modelo Relacional Propuesto (SQL) |
| :--- | :--- | :--- |
| **Mecanismo de Almacenamiento** | Archivos XML de clave-valor nativos de Android y archivo JSON estático en assets. | Motor de base de datos relacional (SQLite local / PostgreSQL en servidor). |
| **Integridad Referencial** | Nula. La relación entre evaluaciones y estudiantes se maneja manualmente por strings en memoria. | Forzada por claves foráneas (FOREIGN KEY) con borrado y actualización en cascada. |
| **Transaccionalidad (ACID)** | No soportada. Si falla la escritura en disco, se produce corrupción o desincronización (Fallo prueba 15). | Soportada mediante transacciones atómicas (BEGIN TRANSACTION ... COMMIT / ROLLBACK). |
| **Concurrencia** | Vulnerable a sobrescritura asíncrona (*Lost Update*) ante respuestas fuera de orden (Fallo prueba 13). | Controlada mediante bloqueo a nivel de fila y control de concurrencia optimista (ersion_id). |
| **Persistencia de Fragmentos RAG** | Solo fragmentos estáticos en assets. Los fragmentos dinámicos en RAM se pierden al reiniciar. | Persistente. Todos los fragmentos extraídos de nuevos PDFs se almacenan en la tabla ragmentos_rag. |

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
  2. El archivo base de fragmentos documentales indexed_chunks.json se encuentra disponible en memoria.
* **Flujo Principal:**
  1. El estudiante accede a la pantalla del Historiador IA desde la barra de navegación o botón flotante.
  2. El sistema despliega el historial previo del chat y el banner informativo sobre fuentes exclusivas.
  3. El estudiante redacta su consulta en el campo de texto y pulsa el botón de envío.
  4. El sistema agrega inmediatamente el mensaje del usuario a la lista visual e invoca AIService.askHistorian().
  5. RetrievalEngine ejecuta la búsqueda BM25 sobre los fragmentos indexados.
  6. El sistema comprueba que el mejor fragmento supere los umbrales de evidencia ( \ge 3.2$ y  \ge 0.35$).
  7. RAGResponseGenerator compone la respuesta textual pedagógica incorporando las citas documentales (título, sección y página).
  8. La interfaz presenta la tarjeta de respuesta del Historiador IA con las fuentes referenciadas.
* **Flujos Alternativos:**
  * *4a. Sugerencia rápida:* El estudiante pulsa uno de los temas sugeridos en chips (ej. *"¿Qué ocurrió el 9 de enero?"*). El sistema ejecuta el flujo desde el paso 4.
  * *6a. Disponibilidad de Gemini API:* Si se suministró GEMINI_API_KEY en tiempo de compilación y hay conexión a Internet, el sistema envía los fragmentos a la API de Gemini para estilizar la respuesta antes de presentarla.
* **Excepciones:**
  * *6b. Falta de evidencia documental (Abstención):* Si la puntuación máxima es menor a 3.2 o el ratio de cobertura es menor a 0.35, el sistema retorna el mensaje de abstención formal: *"No encuentro información suficiente en los documentos históricos autorizados para responder con certeza a su consulta"*.
  * *6c. Falla de red en API externa:* Si la llamada a Gemini excede el timeout (10s) o falla la conexión, el bloque catch (_) conmuta inmediatamente al generador local determinista sin mostrar error al estudiante.
* **Postcondiciones:** El mensaje del usuario y la respuesta del asistente quedan registrados en la sesión activa del chat.

---

#### Ficha de Caso de Uso: CU-11 – Registrar y Modificar Calificaciones
* **Nombre:** Registrar y Modificar Calificaciones de Estudiantes.
* **Actor Principal:** Docente.
* **Objetivo:** Asentar una calificación numérica de 0.0 a 100.0 puntos a un estudiante evaluado, computar su nivel de logro pedagógico y actualizar el historial en almacenamiento local.
* **Precondiciones:**
  1. El usuario está autenticado con rol 	eacher.
  2. Existen estudiantes disponibles en el directorio del docente.
* **Flujo Principal:**
  1. El docente accede a la pantalla de Evaluaciones y pulsa *"Registrar Calificación"*.
  2. El sistema despliega el formulario modal EvaluationRegisterScreen.
  3. El docente selecciona el estudiante, el módulo histórico, la sección temática e ingresa el título de la actividad.
  4. El docente digita la calificación numérica (ej. 88.0 pts) y redacta observaciones formativas.
  5. El sistema valida en tiempo real que la nota esté en el rango 0.0 a 100.0 y computa el nivel cualitativo (ej. "Bueno").
  6. El docente pulsa *"Guardar Calificación"*.
  7. EvaluationStorageService actualiza la colección en memoria y persiste el registro en cademic_evaluations_v1 de SharedPreferences.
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
  1. El docente accede a la pestaña *"Reportes y Analíticas"* en TeacherEvaluationsScreen.
  2. El sistema muestra los indicadores consolidados: promedio general, tasa de aprobación y estudiantes en rezago.
  3. El docente selecciona el formato deseado (*"Exportar a PDF"* o *"Exportar a Excel (CSV)"*).
  4. ReportExportService genera el archivo físico correspondiente en el directorio de documentos de la app.
  5. El sistema presenta un diálogo de confirmación que detalla la cantidad de registros incluidos, el promedio calculado y la ruta local del archivo generado.
* **Flujos Alternativos:**
  * *1a. Filtrado previo:* El docente aplica filtros por rango de fecha, módulo o nivel de rendimiento antes del paso 3; el reporte generado incluye únicamente los registros filtrados.
* **Excepciones:**
  * *2a. Sin registros para exportar:* Si no hay evaluaciones que coincidan con el filtro, el sistema deshabilita las opciones de exportación y notifica al docente.
* **Postcondiciones:** El archivo generado (.pdf o .csv) queda disponible en el almacenamiento del dispositivo para ser compartido por correo institucional o mensajería oficial.

---

# 25. Modelo de Análisis

### 25.1. Diagrama de Clases (Modelo de Objetos de Dominio)

`mermaid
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
`

### 25.2. Identificación de Clases (Entidad, Frontera y Control)

| Tipo de Clase | Nombre de la Clase en Código | Responsabilidad Arquitectónica Principal |
| :--- | :--- | :--- |
| **Entidad (Entity)** | UserModel | Representa la identidad, credenciales y rol del usuario (student o 	eacher). |
| **Entidad (Entity)** | EducationalDocumentModel | Modela los metadatos y ubicación física de documentos PDF educativos. |
| **Entidad (Entity)** | DocumentChunk | Modela la unidad mínima de texto indexado para recuperación semántica RAG. |
| **Entidad (Entity)** | AcademicEvaluationModel | Modela una evaluación académica formal, puntaje y nivel de desempeño. |
| **Entidad (Entity)** | StudentTrackingModel | Modela el expediente estudiantil, horas de estudio y progreso curricular. |
| **Entidad (Entity)** | ChatMessageModel | Modela los mensajes del chat y referencias documentales del Historiador IA. |
| **Frontera (Boundary)** | LoginScreen / TeacherLoginScreen | Captura credenciales del usuario y valida formato antes de invocar autenticación. |
| **Frontera (Boundary)** | HomeScreen / TeacherDashboardScreen | Presenta paneles de control con resúmenes reactivos según el rol autenticado. |
| **Frontera (Boundary)** | ContemporaneaContent | Despliega escenas históricas de 1964, visor de PDF y galería de imágenes. |
| **Frontera (Boundary)** | HistorianScreen | Interfaz conversacional del chat RAG con barra de entrada y tarjetas de citas. |
| **Frontera (Boundary)** | TeacherEvaluationsScreen | Cuadrícula de calificaciones, barra de filtros y disparadores de exportación. |
| **Control (Control)** | AuthService | Orquesta la autenticación, validación de contraseñas y persistencia de sesión. |
| **Control (Control)** | AIService | Coordina la invocación RAG, el fallback a generador local y la consulta a Gemini. |
| **Control (Control)** | RetrievalEngine | Ejecuta la tokenización, cálculo BM25 y evaluación de umbrales documentales. |
| **Control (Control)** | DocumentIndexerService | Extrae texto de PDFs y administra la colección en memoria de fragmentos RAG. |
| **Control (Control)** | EvaluationStorageService | Gestiona el almacenamiento CRUD y cálculos de analíticas grupales docentes. |
| **Control (Control)** | ReportExportService | Compone documentos PDF vectorizados y hojas de cálculo CSV bajo norma RFC 4180. |
| **Control (Control)** | TTSService | Controla el ciclo de vida del motor de síntesis de voz y la barra flotante. |

---

# 26. Análisis de Relaciones entre Módulos

### 26.1. Relación de Asociación
* La clase [EvaluationStorageService](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/evaluation_storage_service.dart) se asocia con [AcademicEvaluationModel](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/models/academic_evaluation_model.dart), manteniendo una lista de instancias en memoria que serializa y deserializa mediante métodos 	oJson() y romJson().
* [AIService](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/ai_service.dart) se asocia con [RetrievalEngine](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/rag/retrieval_engine.dart) y [DocumentIndexerService](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/rag/document_indexer_service.dart) para delegar las fases de indexación y búsqueda documental.

### 26.2. Relación de Generalización (Herencia)
* En el framework Flutter, todas las pantallas y componentes visuales heredan de las clases abstractas StatefulWidget o StatelessWidget.
* Las clases de estado (como _TeacherEvaluationsScreenState) extienden de State<TeacherEvaluationsScreen> y utilizan mixins como SingleTickerProviderStateMixin para el control de pestañas animadas.

### 26.3. Relación de Agregación
* La entidad [ChatMessageModel](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/models/chat_message_model.dart) contiene una agregación de objetos RAGReference. Una referencia documental puede existir conceptualmente de forma independiente al mensaje, pero se agrupa en él para sustentar la respuesta de IA.

### 26.4. Concepto de Composición
* Un objeto [EducationalDocumentModel](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/models/document_model.dart) se compone conceptualmente de múltiples fragmentos [DocumentChunk](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/models/rag_chunk_model.dart). Si se elimina el documento de la biblioteca docente, todos sus fragmentos indexados asociados son purgados de la memoria del motor RAG (emoveDocumentChunks(docId)).

### 26.5. Relaciones Reflexivas y Prevención de Dependencias Circulares
* El sistema evita dependencias circulares mediante un flujo unidireccional: las capas de presentación (screens/) consumen la capa de servicios (services/), y los servicios manipulan la capa de datos (models/). Ningún modelo de datos importa servicios ni componentes visuales.

---

# 27. Modelo OSSIM

### 27.1. Declaración Académica de Estado
El presente apartado corresponde a la sección número 27 de la PLANTILLA SEMESTRAL INGENIERIA DE SOFTWARE II.pdf de la Facultad de Ingeniería de Sistemas Computacionales de la Universidad Tecnológica de Panamá. 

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

`mermaid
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
`

1. **Vista Lógica:** Describe las clases, abstracciones y relaciones conceptuales del sistema que satisfacen los requerimientos funcionales de estudiantes y docentes.
2. **Vista de Desarrollo:** Detalla la organización del código fuente en paquetes Dart, módulos del proyecto y dependencias de bibliotecas.
3. **Vista de Procesos:** Analiza el comportamiento dinámico, subprocesos asíncronos (*Futures*, *Streams*) y manejo de concurrencia.
4. **Vista Física (Despliegue):** Modela la topología de hardware, el empaquetado APK y los nodos de almacenamiento en el dispositivo móvil Android.
5. **Vista de Escenarios (+1):** Conjunto de casos de uso críticos que enlazan y validan la consistencia de las cuatro vistas restantes.

---

# 29. Vistas Arquitectónicas Detalladas

### 29.1. Vista Lógica

#### 29.1.1. Diagrama de Clases del Dominio Principal

`mermaid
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
`

#### 29.1.2. Diagrama de Comunicación entre Capas

`mermaid
flowchart LR
    UI[Capa Presentación\nScreens / Widgets] -->|1. Invocación asíncrona| SVC[Capa Servicios\nControladores Dart]
    SVC -->|2. Instanciación / Validación| DOM[Capa Dominio\nModelos de Datos]
    SVC -->|3. Serialización JSON| PER[Capa Persistencia\nSharedPreferences / File]
    PER -->|4. Retorno de estado| SVC
    SVC -->|5. Renderizado reactivo| UI
`

---

### 29.2. Vista de Desarrollo

#### 29.2.1. Diagrama de Componentes Físicos

`mermaid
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
`

#### 29.2.2. Diagrama de Paquetes del Repositorio

`mermaid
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
`

---

### 29.3. Vista de Procesos

#### 29.3.1. Diagrama de Actividad: Flujo Asíncrono de Consulta RAG y Generación

`mermaid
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
`

---

### 29.4. Vista Física o de Despliegue

#### 29.4.1. Diagrama de Despliegue de Hardware y Nodos de Software

`mermaid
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
`

---

### 29.5. Escenarios (+1)

#### 29.5.1. Diagrama de Caso de Uso General Integrador
Los escenarios de uso unen y validan las cuatro vistas arquitectónicas:

`mermaid
flowchart LR
    subgraph Escenario 1: Aprendizaje Autónomo del Estudiante
        S1["Estudiante inicia app (Vista Física)\nLee PDF y escucha TTS (Vista Desarrollo)\nPregunta a Historiador IA (Vista Lógica)\nEjecuta RAG en memoria (Vista Procesos)"]
    end

    subgraph Escenario 2: Gestión y Evaluación Docente
        S2["Docente carga PDF local (Vista Desarrollo)\nAsienta nota en SharedPreferences (Vista Lógica)\nCalcula analíticas grupales (Vista Procesos)\nExporta actas PDF/CSV a disco (Vista Física)"]
    end

    E["Estudiante"] --> S1
    D["Docente"] --> S2
`

---

# Glosario de Términos y Siglas

* **ABI (Application Binary Interface):** Interfaz binaria de aplicación que define el conjunto de instrucciones de código máquina para arquitecturas de procesador en Android (rm64-v8a, rmeabi-v7a, x86_64).
* **AST (Abstract Syntax Tree):** Árbol de sintaxis abstracta; representación estructural del código fuente utilizada por lutter analyze para verificar tipos y reglas de estilo sin ejecutar el software.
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
* **UTF-8 BOM (Byte Order Mark):** Marca de orden de bytes (\uFEFF) situada al inicio de un archivo de texto para forzar a programas como Microsoft Excel a interpretar acentos en español sin corrupción de caracteres.
* **UTP:** Universidad Tecnológica de Panamá; institución académica donde se desarrolla el proyecto en la Facultad de Ingeniería de Sistemas Computacionales.

---

# Anexo Técnico: Registro de Defectos y Oportunidades de Mejora

En cumplimiento de la instrucción obligatoria de no ocultar fallas técnicas, a continuación se documentan los **27 defectos identificados en las pruebas de caja blanca** del laboratorio (215 aprobadas, 27 fallidas; 88.84% de éxito), los cuales representan la hoja de ruta de mantenimiento correctivo del software:

| Módulo del Sistema | Prueba Fallida | Defecto Identificado | Causa Raíz en Código | Recomendación Arquitectónica |
| :--- | :---: | :--- | :--- | :--- |
| **Evaluaciones** | Test 13 | Sobrescritura asíncrona de notas (*Lost Update*). | saveEvaluation no valida estampa de tiempo ni versión incremental. | Implementar control de concurrencia optimista con campo ersionId en el modelo. |
| **Evaluaciones** | Test 14 | Comillas dobles en actividades rompen el CSV. | generateExcelReport no duplica comillas ("") según la norma RFC 4180. | Aplicar sanitización estricta con .replaceAll('"', '""') en todos los campos exportados. |
| **Evaluaciones** | Test 15 | Corrupción de lista en memoria ante fallo de guardado. | La lista en memoria se muta antes de confirmar setString en disco. | Implementar patrón transaccional con reversión (*rollback*) en bloque catch. |
| **Historiador IA** | Test 13 | Consultas simultáneas intercalan turnos de chat. | _messages.add se invoca concurrentemente sin sincronización. | Implementar cola de mensajes secuencial (*FIFO*) o candado asíncrono (*Mutex*). |
| **Historiador IA** | Test 14 | Falta de identificador de correlación en mensajes. | ChatMessageModel carece de atributo eplyToId o correlationId. | Incorporar identificador de correlación en el modelo para ordenar respuestas fuera de orden. |
| **Historiador IA** | Test 15 | Consultas RAG en vuelo no se cancelan al salir. | AIService no implementa señal de aborto (CancellationToken). | Exponer método de cancelación que invoque http.Client.close() al desmontar la vista. |
| **Gestión Documental** | Test 10 | deleteDocument falla silenciosamente ante ID inválido. | Retorna booleano alse en lugar de lanzar una excepción descriptiva. | Estandarizar el lanzamiento de DocumentNotFoundException. |
| **Gestión Documental** | Test 13 | Flag isIndexed se marca en 	rue si falla la extracción. | Asignación prematura del estado antes de evaluar el conteo de fragmentos. | Condicionar el flag a que ddedChunks > 0. |
| **Gestión Documental** | Test 14 | updateDocument no realiza inserción (*upsert*). | Falla si el documento no preexiste en la colección local. | Incorporar lógica de inserción si el ID no se encuentra en el índice actual. |
| **Autenticación** | Test 6 | Permite acceso docente a correos con subcadena "profesor". | Comprobación laxa cleanEmail.contains('profesor'). | Restringir el acceso a dominios oficiales estrictos (@meduca.gob.pa). |
| **Autenticación** | Test 8 | Genera usuario mock para credenciales inexistentes. | Fallback permisivo en signIn para pruebas tempranas. | Rechazar credenciales no registradas con InvalidCredentialsException. |
| **Autenticación** | Test 13 | Inconsistencia en mensajes de excepción de credenciales. | Mensajes dispares entre signIn y signInTeacher. | Estandarizar el catálogo de mensajes de error de autenticación. |
| **Contenido 1964** | Test 13 | Descargas duplicadas simultáneas del mismo módulo. | DownloadService no bloquea streams de descarga concurrentes. | Implementar mapa de streams activos para reutilizar la descarga en curso. |
| **Contenido 1964** | Test 14 | pauseDownload no congela el progreso asíncrono. | El temporizador periódico de simulación no se detiene al pausar. | Cancelar explícitamente el objeto Timer o pausar la suscripción del stream. |
| **Contenido 1964** | Test 15 | ModuleDetailScreen arroja RangeError por índice 2. | Acceso fijo a índice [2] en lista que solo contiene un módulo. | Comprobar longitud de la lista antes del acceso posicional. |
| **Seguimiento** | Test 10 | ddStudent acepta nombres y correos vacíos. | Ausencia de validaciones de obligatoriedad en el método. | Incorporar guardas que lancen ArgumentError ante cadenas vacías. |
| **Seguimiento** | Test 11 | Bitácora grupal sin ordenamiento cronológico. | Concatena actividades sin aplicar sort() por fecha. | Ordenar la bitácora resultante mediante DateTime.parse(). |
| **Seguimiento** | Test 14 | Directorio carece de método de reinicio/vaciado. | Falta de método esetForTesting() en el singleton. | Exponer método de vaciado para pruebas de aislamiento. |
| **Progreso** | Test 9 | Peticiones asíncronas causan *Lost Update* en página PDF. | setPdfLastPage no verifica que la página nueva sea mayor a la anterior. | Forzar monotonicidad: actualizar únicamente si 
ewPage > currentPage. |
| **Progreso** | Test 13 | markMaterialAsViewed acepta IDs en blanco. | No valida si el identificador del material es una cadena vacía. | Rechazar identificadores vacíos con validación de expresiones regulares. |
| **Progreso** | Test 15 | ContentService.markAsViewed carece de rollback atómico. | No restablece el estado del material si falla el almacenamiento. | Implementar patrón transaccional con reversión de estado en memoria. |
| **Perfil y Ajustes** | Test 5 | updateProfile acepta correos malformados. | No implementa validación sintáctica de formato de correo. | Validar correos con la expresión regular oficial de la norma RFC 5322. |
| **Perfil y Ajustes** | Test 9 | Preferencias en SettingsScreen no se persisten en disco. | Los interruptores de la UI se manejan únicamente con setState. | Enlazar los cambios con claves específicas en SharedPreferences. |
| **Perfil y Ajustes** | Test 12 | AuthService.updateProfile es de tipo oid. | Firma de método síncrona que impide el uso de wait. | Refactorizar la firma a Future<void> para sincronización transaccional. |
| **Narración TTS** | Test 13 | Múltiples pulsaciones rápidas colisionan llamadas nativas. | Falta de protección contra pulsaciones rápidas (*debounce/mutex*). | Implementar bandera booleana _isSpeaking o cola de exclusión mutua. |
| **Narración TTS** | Test 14 | Progreso se calcula con temporizador periódico artificial. | No utiliza el callback nativo setProgressHandler del motor. | Sincronizar el avance mediante los eventos oficiales de lutter_tts. |
| **Narración TTS** | Test 15 | Fallos del motor nativo se silencian con stop(). | El manejador de errores apaga el audio sin exponer mensaje a UI. | Exponer una variable reactiva errorMessage y emitir notificación. |
