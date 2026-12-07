# build_md_part1.ps1
# Portada, Control de Versiones, Secciones 1 a 7
$ErrorActionPreference = "Stop"
$mdPath = "c:\Users\Daniel Ubarte\Documents\Proyecto_ISA\docs\DOCUMENTO_VISION_REQUERIMIENTOS_ARQUITECTURA_PANAMA_HISTORICA.md"

$p1 = @"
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
**Ubicación del Repositorio:** `C:\Users\Daniel Ubarte\Documents\Proyecto_ISA`  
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
El software documentado en la presente especificación técnica se denomina oficialmente **Panamá Histórica** (identificador técnico en el compilador: `panama_historica`, `com.example.panama_historica`).

### 1.2. Descripción del Software
Panamá Histórica es una aplicación móvil nativa desarrollada con el framework **Flutter** y el lenguaje de programación **Dart**. Su objetivo fundamental es enriquecer la experiencia de aprendizaje de la historia patria panameña en estudiantes de educación media (undécimo grado), mediante el acceso a contenidos digitales fidedignos, visualización nativa de documentos y fotografías históricas testimoniales, narración asistida por síntesis de voz (Text-to-Speech) y un asistente pedagógico inteligente denominado **Historiador IA**, fundamentado en una arquitectura de Recuperación Aumentada por Generación (RAG) determinista que opera sin alucinaciones y prioriza la ejecución local (*offline-first*).

Asimismo, el software integra un subsistema administrativo para el rol **Docente**, el cual permite gestionar la biblioteca documental en formato PDF, registrar calificaciones académicas, visualizar analíticas grupales de rendimiento y exportar informes oficiales en formatos PDF y hojas de cálculo CSV estructuradas.

### 1.3. Versión o Release
La versión documentada corresponde al **Release 1.0.0+1**, configurada en el archivo `pubspec.yaml`, ejecutándose en el entorno de desarrollo sobre el motor **Flutter 3.47.5 (channel stable)** y **Dart Tools 3.13.4**.

### 1.4. Componentes Cubiertos por el Documento
El presente documento abarca la totalidad del sistema de software desarrollado en el repositorio, incluyendo:
1. **Módulo de Autenticación y Control de Sesión Local:** Gestión de credenciales, roles institucionales (`student` y `teacher`) y persistencia no volátil de sesión.
2. **Módulo del Estudiante:** Pantalla principal (Dashboard), navegación por módulos históricos, lectura interactiva del 9 de enero de 1964, visor nativo de PDF (`flutter_pdfview`), visor de fotografías y panel de seguimiento de avance personal.
3. **Módulo de Accesibilidad:** Motor de síntesis de voz (`flutter_tts`) con barra flotante de reproducción, pausa y control dinámico de velocidad.
4. **Módulo del Historiador IA:** Motor de recuperación léxico-semántica BM25 adaptado al español, control de umbrales documentales estrictos, motor de generación pedagógica local y adaptador de fallback a Gemini API.
5. **Módulo del Docente:** Dashboard administrativo, directorio de estudiantes, gestión documental (CRUD local), módulo de evaluación y analíticas, y servicio de exportación oficial a PDF y CSV.
6. **Módulo de Persistencia y Modelos de Dominio:** Entidades de datos serializadas en `SharedPreferences` y corpus documental pre-indexado en archivos JSON estáticos.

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
  2. Diseñar un motor de recuperación de información (RAG) con umbrales de abstención documental estrictos ($Score \ge 3.2$).
  3. Proveer al docente un sistema de registro y exportación de calificaciones en formatos PDF y CSV (RFC 4180).
  4. Demostrar la viabilidad de una arquitectura *offline-first* para entornos escolares con conectividad intermitente.

### 2.5. Delimitación del Alcance y Limitaciones Actuales
* **Alcance Actual (Versión 1.0.0+1):**
  * Plataforma Android (minSdk 24, compileSdk 36, targetSdk 36 - Android 16).
  * Módulo histórico especializado implementado al 100%: "Panamá Contemporánea" (9 de enero de 1964).
  * Base de conocimientos pre-indexada de 183 fragmentos documentales estáticos.
  * Persistencia local de notas, sesión y documentos mediante `SharedPreferences`.
* **Limitaciones Técnicas Identificadas (No Ocultadas):**
  * La indexación de nuevos PDFs cargados por el docente es volátil (reside en la RAM del singleton y no se persiste a disco tras reiniciar la app).
  * El directorio de alumnos opera sobre 5 perfiles semilla en memoria sin conexión a bases de datos de matrícula escolar.
  * No existe un servidor backend activo en la nube; la sincronización remota es un contrato cliente pendiente de despliegue.
  * Se excluye explícitamente la Realidad Aumentada (AR Foundation / Unity) por directriz del proyecto.

---

# 3. Referencias

| Título de la Referencia | Autor / Organización | Versión / Fecha | Ubicación / Identificador |
| :--- | :--- | :---: | :--- |
| **Plantilla Semestral de Ingeniería de Software II** | Facultad de Ingeniería de Sistemas Computacionales (UTP) | 2026 | `PLANTILLA SEMESTRAL INGENIERIA DE SOFTWARE II.pdf` |
| **Ley 81 de 2019 sobre Protección de Datos Personales** | Asamblea Nacional de la República de Panamá | 26 de marzo de 2019 | Gaceta Oficial Digital N° 28741-A |
| **El 9 de enero de 1964: lo que no me contaron** | Wendy Tribaldos (Investigación Documental) | 2023 | `assets/modules/contemporanea/documents/PDF_9 ENERO 1964_WTRIBALDOS_2023.pdf` |
| **Common Format and MIME Type for CSV Files (RFC 4180)** | Y. Shafranovich / Internet Engineering Task Force (IETF) | Octubre de 2005 | IETF Standards Track RFC 4180 |
| **Flutter Framework Documentation & Engine Specs** | Google LLC / Flutter Authors | v3.47.5 (2026) | `https://docs.flutter.dev` |
| **Dart Language and Tools Reference Manual** | Google LLC / Dart Team | v3.13.4 (2026) | `https://dart.dev` |
| **Android Developer API Reference (API Level 36)** | Google LLC / Android Open Source Project (AOSP) | Android 16 (2026) | `https://developer.android.com` |
| **Syncfusion Flutter PDF Library User Guide** | Syncfusion Inc. | v35.1.41 (2026) | `https://help.syncfusion.com/flutter/pdf/overview` |
| **Informe de Pruebas de Caja Blanca - Panamá Histórica** | Daniel Ubarte (Auditoría de Calidad UTP) | Noviembre de 2026 | [Informe_Pruebas_Caja_Blanca_Panama_Historica.docx](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/Informe_Pruebas_Caja_Blanca_Panama_Historica.docx) |

---

# 4. Funcionalidades del Producto

Las funcionalidades del sistema han sido auditadas directamente contra el código fuente, catalogándose con estricta veracidad técnica:

### 4.1. Funcionalidades Totalmente Implementadas y Operativas (12 en total):
1. **Autenticación y Control de Sesión:** Validación de credenciales locales para los roles `student` y `teacher`, con persistencia en `SharedPreferences` ([lib/services/auth_service.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/auth_service.dart)).
2. **Dashboard del Estudiante:** Interfaz principal con saludo, estadísticas de horas de estudio, documentos leídos y acceso a módulos temáticos ([lib/screens/home/home_screen.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/screens/home/home_screen.dart)).
3. **Dashboard del Docente:** Panel administrativo centralizado con acceso a documentos, expediente de alumnos y evaluaciones ([lib/screens/teacher/teacher_dashboard_screen.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/screens/teacher/teacher_dashboard_screen.dart)).
4. **Contenido Histórico Especializado (1964):** Módulo temático de Panamá Contemporánea con escenas cronológicas y textos formativos ([lib/modules/contemporanea/contemporanea_content.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/modules/contemporanea/contemporanea_content.dart)).
5. **Visor Nativo de Documentos PDF:** Renderizador integrado de documentos históricos basado en `flutter_pdfview` con salto de página ([lib/modules/contemporanea/widgets/pdf_viewer_widget.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/modules/contemporanea/widgets/pdf_viewer_widget.dart)).
6. **Visor de Fotografías Testimoniales:** Modal interactivo para inspección visual de imágenes históricas del 9 de enero ([lib/modules/contemporanea/widgets/image_viewer_widget.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/modules/contemporanea/widgets/image_viewer_widget.dart)).
7. **Narración Asistida por Voz (TTS):** Síntesis de voz en español mediante `flutter_tts` con controles flotantes de reproducción y pausa ([lib/services/tts_service.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/tts_service.dart)).
8. **Historiador IA con Motor RAG Local:** Asistente conversacional con algoritmo BM25 sobre 183 fragmentos locales y citas documentales ([lib/services/rag/retrieval_engine.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/rag/retrieval_engine.dart)).
9. **Gestión Documental Docente (CRUD Local):** Catálogo para registrar, visualizar y eliminar documentos en el dispositivo ([lib/services/document_storage_service.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/document_storage_service.dart)).
10. **Registro y Edición de Calificaciones:** Formulario modal docente para asentar calificaciones numéricas (0-100 pts) y nivel de logro ([lib/services/evaluation_storage_service.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/evaluation_storage_service.dart)).
11. **Cálculo de Analíticas Académicas:** Algoritmos matemáticos en memoria para cálculo de promedio, varianza y alertas de rezago ([lib/services/evaluation_storage_service.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/evaluation_storage_service.dart)).
12. **Generación y Exportación de Reportes:** Creación de documentos oficiales en PDF binario (`syncfusion_flutter_pdf`) y hojas de cálculo CSV estructuradas ([lib/services/report_export_service.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/report_export_service.dart)).

### 4.2. Funcionalidades Parcialmente Implementadas (6 en total):
13. **Perfil de Usuario:** Visualiza los datos de sesión, pero el método de edición en `AuthService` es síncrono (`void`) e impide transaccionalidad asíncrona.
14. **Configuración de Preferencias:** Los ajustes de interfaz en `SettingsScreen` solo residen en el estado del widget (`setState`) y se pierden al cerrar la app.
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

```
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
```

El software prioriza la ejecución autónoma en el dispositivo del alumno. Cuando un estudiante realiza una consulta en el chat del Historiador IA, el sistema no recurre a la web abierta; busca en milisegundos coincidencias en el corpus de fragmentos autorizados por el docente. Si no existe respaldo documental fehaciente, el sistema aplica una política de abstención pedagógica. Al mismo tiempo, el docente dispone de herramientas que eliminan el cálculo manual de notas y simplifican la rendición de cuentas institucionales ante MEDUCA.

---

# 6. Clases y Características de Usuarios

En apego estricto a las entidades implementadas en el código (`UserRole`), se identifican exclusivamente dos actores humanos externos:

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
  * Acceso al panel institucional mediante credenciales docentes autorizadas (`@meduca.gob.pa`).
  * Gestión documental: Cargar nuevos documentos PDF desde el almacenamiento del dispositivo, clasificarlos y eliminarlos.
  * Indexación automática de textos para alimentar el conocimiento del Historiador IA.
  * Registro, edición y eliminación de calificaciones académicas de los estudiantes asignados.
  * Acceso al módulo de analíticas grupales y alertas pedagógicas tempranas.
  * Generación y exportación de informes oficiales en PDF y hojas de cálculo CSV estructuradas.

### 6.3. Administrador del Sistema (Rol Propuesto - No Implementado)
* **Aclaración Académica:** En el código actual **NO existe una clase, enum o pantalla para el rol Administrador**. En el modelo conceptual futuro se plantea como un actor técnico encargado de gestionar altas institucionales en un eventual servidor central, pero no interactúa con la aplicación móvil actual.

---

# 7. Entorno Operativo

La configuración del entorno de ejecución ha sido verificada en `android/app/build.gradle.kts`, `pubspec.yaml` y el motor del SDK:

| Componente del Entorno | Versión / Parámetro Técnico | Evidencia / Origen |
| :--- | :--- | :--- |
| **Framework Base** | Flutter 3.47.5 (Channel Stable) | Motor instalado en `C:\src\flutter` |
| **Lenguaje de Programación** | Dart 3.13.4 (DevTools 2.60.0) | Compilador nativo Dart Tools |
| **Restricción de SDK en Proyecto** | `sdk: '>=3.0.0 <4.0.0'` | [pubspec.yaml:7](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/pubspec.yaml#L7) |
| **Sistema Operativo Objetivo** | Android (AOSP) | Plataforma móvil principal soportada |
| **Nivel de API Mínimo (`minSdk`)** | **API 24 (Android 7.0 Nougat)** | `FlutterExtension.minSdkVersion = 24` en Flutter Gradle Plugin |
| **Nivel de API Destino (`targetSdk`)** | **API 36 (Android 16 - Baklava)** | [android/app/build.gradle.kts:23](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/android/app/build.gradle.kts#L23) |
| **Compilación de Plataforma (`compileSdk`)** | **API 36** (Build Tools 36.0.0) | [android/app/build.gradle.kts:9](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/android/app/build.gradle.kts#L9) |
| **Entorno Java / Kotlin** | OpenJDK 17 (`JavaVersion.VERSION_17`, `jvmTarget = JVM_17`) | [android/app/build.gradle.kts:13,47](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/android/app/build.gradle.kts#L13-L47) |
| **Arquitecturas de CPU en APK** | `arm64-v8a`, `armeabi-v7a`, `x86_64` | Verificado inspeccionando binarios en `app-debug.apk` |
| **Mecanismo de Persistencia Local** | `SharedPreferences` (Almacenamiento no volátil XML Android) | Plugin oficial `shared_preferences: ^2.2.2` |
| **Manejo de Rutas Locales** | Almacenamiento privado de aplicación (`path_provider: ^2.1.2`) | Directorio `getApplicationDocumentsDirectory()` |
| **Permisos de Plataforma Declarados** | Almacenamiento local, audio/altavoz y acceso a red | `android/app/src/main/AndroidManifest.xml` |

"@

[System.IO.File]::WriteAllText($mdPath, $p1, [System.Text.Encoding]::UTF8)
Write-Host "Parte 1 completada exitosamente."
