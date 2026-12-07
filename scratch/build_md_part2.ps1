# build_md_part2.ps1
# Secciones 8 a 14
$ErrorActionPreference = "Stop"
$mdPath = "c:\Users\Daniel Ubarte\Documents\Proyecto_ISA\docs\DOCUMENTO_VISION_REQUERIMIENTOS_ARQUITECTURA_PANAMA_HISTORICA.md"

$p2 = @"

---

# 8. Requerimientos Funcionales

Los requerimientos funcionales se encuentran organizados por módulos del sistema, asignando a cada uno un identificador unívoco y detallando su comportamiento:

### 8.1. Módulo de Autenticación y Control de Sesión

#### RF-AUT-001: Inicio de Sesión Diferenciado por Roles
* **Prioridad:** Alta.
* **Acción Iniciadora:** El usuario introduce su correo electrónico y contraseña en la pantalla de acceso ([lib/screens/auth/login_screen.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/screens/auth/login_screen.dart)).
* **Comportamiento Esperado:** El sistema valida las credenciales contra el catálogo local de `AuthService`. Si el correo contiene dominio institucional docente o credencial registrada, inicializa la sesión con `UserRole.teacher` y redirige al Dashboard Docente; en caso contrario, asigna `UserRole.student` y redirige al Dashboard Estudiantil.
* **Manejo de Errores:** Si los campos están vacíos o la contraseña no coincide, emite una excepción que se muestra en un SnackBar descriptivo en la interfaz.

#### RF-AUT-002: Registro de Estudiantes
* **Prioridad:** Media.
* **Acción Iniciadora:** El estudiante completa el formulario en [lib/screens/auth/register_screen.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/screens/auth/register_screen.dart).
* **Comportamiento Esperado:** Registra un nuevo perfil estudiantil asignando rol inmutable de estudiante, evitando la autoasignación de privilegios docentes.

#### RF-AUT-003: Persistencia de Sesión Activa
* **Prioridad:** Alta.
* **Acción Iniciadora:** Inicio exitoso de sesión o apertura de la aplicación desde el estado cerrado.
* **Comportamiento Esperado:** Almacena la entidad del usuario en formato JSON en `SharedPreferences` (`user_session`). Al reiniciar la app, `SplashScreen` verifica la clave y restaura la sesión sin solicitar credenciales nuevamente.

---

### 8.2. Módulo de Contenido Histórico (Panamá Contemporánea)

#### RF-HIS-001: Navegación Cronológica de Escenas de 1964
* **Prioridad:** Alta.
* **Acción Iniciadora:** El estudiante selecciona el módulo de Panamá Contemporánea en el catálogo temático.
* **Comportamiento Esperado:** Carga y despliega en tarjetas dinámicas los hechos históricos del 9, 10 y 11 de enero de 1964, mostrando títulos, fechas, extractos y fuentes documentales verificadas ([lib/modules/contemporanea/contemporanea_content.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/modules/contemporanea/contemporanea_content.dart)).

#### RF-HIS-002: Visualización Nativa de Documentos Históricos en PDF
* **Prioridad:** Alta.
* **Acción Iniciadora:** El estudiante pulsa sobre el botón de lectura del documento de investigación de Wendy Tribaldos.
* **Comportamiento Esperado:** Inicializa el componente `PdfViewerWidget` utilizando la librería nativa `flutter_pdfview`, permitiendo paginación táctil, salto numérico de página y visualización de número de página actual.

#### RF-HIS-003: Galería Testimonial de Imágenes Históricas
* **Prioridad:** Media.
* **Acción Iniciadora:** El estudiante selecciona una fotografía histórica dentro del contenido temático.
* **Comportamiento Esperado:** Abre un visor modal a pantalla completa (`ImageViewerWidget`) con capacidades de zoom interactivo, créditos de la fuente y pie de foto histórico.

---

### 8.3. Módulo de Inteligencia Artificial (Historiador IA con RAG)

#### RF-IA-001: Interfaz Conversacional de Consulta Histórica
* **Prioridad:** Alta.
* **Acción Iniciadora:** El estudiante redacta una duda sobre los sucesos de 1964 en [lib/screens/historian/historian_screen.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/screens/historian/historian_screen.dart).
* **Comportamiento Esperado:** Incorpora el mensaje a la lista visual e invoca asíncronamente a `AIService.askHistorian()`, mostrando un indicador de procesamiento.

#### RF-IA-002: Recuperación Semántica y Evaluación de Umbrales Documentales
* **Prioridad:** Alta.
* **Acción Iniciadora:** Recepción de la consulta textual en `RetrievalEngine.retrieve()`.
* **Comportamiento Esperado:** Normaliza el texto, elimina stopwords en español y computa la relevancia de los 183 fragmentos pre-indexados mediante el algoritmo BM25 ($k_1 = 1.2, b = 0.75$). Aplica bonificaciones por coincidencia de frase exacta (+4.5) y coincidencia de sección (+1.5).

#### RF-IA-003: Abstención Estricta ante Consultas Fuera de Dominio
* **Prioridad:** Crítica.
* **Acción Iniciadora:** El motor BM25 obtiene una puntuación máxima menor al umbral (`topScore < 3.2`) o una cobertura léxica deficiente (`coverageRatio < 0.35`).
* **Comportamiento Esperado:** El sistema detiene la generación de IA y retorna inmediatamente el mensaje oficial de abstención: *"No encuentro información suficiente en los documentos históricos autorizados para responder con certeza..."*, impidiendo la generación de datos inventados.

#### RF-IA-004: Síntesis Pedagógica con Citas Documentales
* **Prioridad:** Alta.
* **Acción Iniciadora:** Superación exitosa de los umbrales de evidencia.
* **Comportamiento Esperado:** Ensambla la respuesta mediante `RAGResponseGenerator.generate()` incorporando fichas de referencia con título del documento, sección, número de página y extracto textual fidedigno. Si se configura `GEMINI_API_KEY`, intenta la generación aumentada por la API de Gemini; ante fallo o timeout, ejecuta el generador local de forma transparente.

---

### 8.4. Módulo de Accesibilidad y Narración por Voz (TTS)

#### RF-TTS-001: Narración en Tiempo Real de Contenidos
* **Prioridad:** Alta.
* **Acción Iniciadora:** El usuario activa el botón flotante de narración por voz ([lib/widgets/tts_floating_bar.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/widgets/tts_floating_bar.dart)).
* **Comportamiento Esperado:** `TTSService` configura el motor `flutter_tts` con idioma `es-ES` o `es-PA` y comienza la lectura auditiva del texto activo en pantalla.

#### RF-TTS-002: Controles Flotantes de Reproducción y Pausa
* **Prioridad:** Media.
* **Acción Iniciadora:** Interacción con los botones de pausa, reanudación o parada en la barra flotante.
* **Comportamiento Esperado:** Detiene o reanuda la emisión de audio sin reiniciar la pantalla ni perder la posición de lectura.

---

### 8.5. Módulo de Gestión Documental Docente

#### RF-DOC-001: Carga e Indexación Local de Documentos PDF
* **Prioridad:** Alta.
* **Acción Iniciadora:** El docente selecciona un archivo PDF local mediante `FilePicker` en [lib/screens/teacher/teacher_add_document_screen.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/screens/teacher/teacher_add_document_screen.dart).
* **Comportamiento Esperado:** Valida que el archivo no supere 50 MB, guarda los metadatos en `DocumentStorageService` y segmenta el texto mediante `DocumentIndexerService.addDocumentFromPdfBytes()` agregando los fragmentos a la memoria del Historiador IA.

#### RF-DOC-002: Administración del Catálogo Documental
* **Prioridad:** Media.
* **Acción Iniciadora:** Acceso a [lib/screens/teacher/teacher_documents_screen.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/screens/teacher/teacher_documents_screen.dart).
* **Comportamiento Esperado:** Lista los documentos disponibles, permitiendo filtrar por categoría (Tratados, Ensayos, Biografías, Actas) y buscar por palabras clave.

#### RF-DOC-003: Eliminación de Documentos Locales
* **Prioridad:** Media.
* **Acción Iniciadora:** Confirmación de eliminación en el diálogo modal del docente.
* **Comportamiento Esperado:** Elimina el registro de `teacher_documents_v1` en `SharedPreferences` y purga sus fragmentos asociados de la memoria del indexador RAG.

---

### 8.6. Módulo de Evaluación, Analíticas y Reportes

#### RF-EVA-001: Registro y Modificación de Calificaciones
* **Prioridad:** Alta.
* **Acción Iniciadora:** Envío del formulario de evaluación en [lib/screens/teacher/evaluation_register_screen.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/screens/teacher/evaluation_register_screen.dart).
* **Comportamiento Esperado:** Asienta la calificación en escala numérica de 0.0 a 100.0 pts, asigna el nivel de desempeño oficial de MEDUCA y persiste la lista en `SharedPreferences` (`academic_evaluations_v1`).

#### RF-EVA-002: Cálculo Automático de Indicadores y Analíticas
* **Prioridad:** Alta.
* **Acción Iniciadora:** Apertura de la pestaña de analíticas en `TeacherEvaluationsScreen`.
* **Comportamiento Esperado:** Computa en memoria el promedio general del grupo, la tasa de aprobación porcentual, la distribución de estudiantes por nivel y la lista de alumnos que requieren reforzamiento académico (nota $< 71.0$).

#### RF-REP-001: Generación de Informes Oficiales en PDF
* **Prioridad:** Alta.
* **Acción Iniciadora:** El docente pulsa el botón *"Exportar a PDF"* en la vista de reportes.
* **Comportamiento Esperado:** `ReportExportService.generatePdfReport()` compone un documento binario `.pdf` vectorizado con membrete institucional de MEDUCA, tarjetas de resumen estadístico y la cuadrícula completa de notas, guardándolo en el almacenamiento de documentos del dispositivo.

#### RF-REP-002: Exportación de Hojas de Cálculo CSV Compatibles con Excel
* **Prioridad:** Alta.
* **Acción Iniciadora:** El docente pulsa el botón *"Exportar a Excel (CSV)"*.
* **Comportamiento Esperado:** Genera un archivo con extensión `.csv` estructurado bajo la norma RFC 4180 con codificación UTF-8 BOM (`\uFEFF`) y punto y coma (`;`) como delimitador, garantizando la apertura automática de columnas y acentos en Microsoft Excel.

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
| **RN-001** | **Aislamiento de Privilegios por Rol (RBAC)** | Los usuarios autenticados con rol `student` tienen estrictamente bloqueado el acceso a las rutas docentes (`/teacher/*`). Cualquier intento de navegación directa redirige al panel estudiantil. |
| **RN-002** | **Umbral Mínimo de Evidencia Documental (RAG)** | En [lib/services/rag/retrieval_engine.dart:38](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/rag/retrieval_engine.dart#L38), ninguna respuesta de IA puede emitirse si la mejor coincidencia del corpus no alcanza un score BM25 mínimo de **`3.2`** (`_defaultMinScoreThreshold = 3.2`). |
| **RN-003** | **Cobertura Léxica Mínima Obligatoria** | En [lib/services/rag/retrieval_engine.dart:219](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/rag/retrieval_engine.dart#L219), si la consulta contiene 3 o más palabras clave y el mejor fragmento cubre menos del **`35%`** de los términos (`coverageRatio < 0.35`), se rechaza la coincidencia para evitar falsos positivos por palabras genéricas. |
| **RN-004** | **Política de Abstención Documental Estricta** | El Historiador IA tiene terminantemente prohibido especular, extrapolar o utilizar conocimientos generales no fundamentados en los documentos cargados. Ante falta de evidencia, emite el mensaje estándar de abstención. |
| **RN-005** | **Escala de Calificaciones Oficial MEDUCA** | Las calificaciones académicas se expresan en un rango continuo de **`0.0 a 100.0` puntos**. La nota mínima de aprobación institucional es de **`71.0` puntos**. |
| **RN-006** | **Clasificación Automática de Desempeño** | En [lib/models/academic_evaluation_model.dart:34-40](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/models/academic_evaluation_model.dart#L34-L40), el sistema calcula el nivel cualitativo de forma inmutable: Sobresaliente ($\ge 90.0$), Bueno ($80.0 - 89.9$), Regular ($71.0 - 79.9$) y Requiere Refuerzo ($< 71.0$). |
| **RN-007** | **Inmutabilidad de Metadatos en Exportaciones** | Los informes en PDF y CSV deben estampar irrevocablemente la fecha y hora de emisión, el nombre del docente evaluador y la institución educativa, garantizando validez probatoria. |
| **RN-008** | **Estructuración CSV bajo Norma RFC 4180** | Los reportes tabulares exportados deben incorporar la marca de orden de bytes UTF-8 BOM (`\uFEFF`) y utilizar el punto y coma (`;`) como separador de campos para garantizar su compatibilidad directa con las versiones en español de Microsoft Excel. |
| **RN-009** | **Límite de Tamaño de Archivos Documentales** | En [lib/screens/teacher/teacher_add_document_screen.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/screens/teacher/teacher_add_document_screen.dart), el sistema rechaza cualquier documento PDF cuyo tamaño exceda los **`50 MB`**, previniendo saturación de memoria RAM en el dispositivo móvil. |
| **RN-010** | **Validación de Credenciales Institucionales** | Para acceder a las funciones docentes mediante el formulario específico, el correo electrónico debe pertenecer a los dominios autorizados de MEDUCA (`@meduca.gob.pa`, `@meduca.edu.pa`) o figurar en el registro local de profesores preautorizados. |
| **RN-011** | **Volatilidad de la Indexación Dinámica** | Se establece como limitación de negocio actual que los fragmentos de texto derivados de nuevos documentos cargados por el docente residen únicamente en la memoria de la sesión y no se serializan a disco, requiriendo reindexación tras reiniciar la app. |
| **RN-012** | **Precedencia de Fallback Offline de IA** | Ante la indisponibilidad de conexión a Internet, ausencia de credenciales de API o demoras superiores a 10 segundos, el sistema debe recurrir automáticamente al generador pedagógico local determinista sin interrumpir la experiencia del estudiante. |

---

# 10. Requerimientos de Interfaces Externas

### 10.1. Interfaces de Usuario (GUI)
* **Filosofía de Diseño:** Implementación basada en **Material Design 3**, optimizada para pantallas táctiles de dispositivos móviles en orientaciones vertical y horizontal.
* **Paleta Cromática Institucional Centralizada ([lib/app/theme.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/app/theme.dart)):**
  * *Azul Profundo del Logo:* `#002B59` (Color primario absoluto; denota solemnidad y rigor académico).
  * *Oro y Ámbar Histórico:* `#C89018` (Acento secundario; prestigio institucional y llamadas a la acción).
  * *Rojo Patrio:* `#D32F2F` (Acento dinámico; representa la gesta heroica del 9 de enero y alertas).
  * *Arena y Superficies:* `#F7F4EE` y `#FFFFFF` (Fondos de lectura con alto contraste para evitar fatiga visual).
* **Navegación e Interacción:** Menú de navegación inferior persistente (`BottomNavBar`) con transiciones suaves, barras flotantes superpuestas para control de audio (`TTSFloatingBar`) y cuadros de diálogo modales con validaciones en tiempo real.

### 10.2. Interfaces de Hardware
* **Dispositivos Móviles Compatibles:** Teléfonos inteligentes y tabletas con arquitectura ARM (32 y 64 bits) y procesadores x86_64.
* **Pantalla y Densidad:** Soporte responsivo para pantallas táctiles desde 5.0 pulgadas en adelante, con resoluciones desde HD (720p) hasta FHD+ (1080p / 1440p).
* **Salida de Audio:** Soporte para altavoces integrados, auriculares con conexión analógica (Jack 3.5 mm) y auriculares inalámbricos Bluetooth mediante los controladores nativos del sistema operativo.
* **Almacenamiento Físico:** Requiere un mínimo de 150 MB de memoria flash interna disponible para la instalación del APK, almacenamiento de base documental y exportación de informes PDF/CSV.

### 10.3. Interfaces de Software
* **Sistema Operativo Base:** Android 7.0 (API 24) en adelante, verificado hasta Android 16 (API 36).
* **Flutter Engine y Plugins Nativos:**
  * `flutter_pdfview (v1.3.2)`: Interfaz con el visor nativo de Android basado en `PdfiumAndroid`.
  * `flutter_tts (v4.2.0)`: Interfaz con el motor nativo `TextToSpeech` de Android (Google TTS / Samsung TTS).
  * `syncfusion_flutter_pdf (v35.1.41)`: Motor gráfico para composición y maquetación de documentos PDF vectorizados.
  * `shared_preferences (v2.2.2)`: Interfaz JNI/NDK para lectura y escritura síncrona en `SharedPreferences` de Android.
  * `file_picker (v13.3.2)`: Interfaz con el Storage Access Framework (SAF) de Android para selección de archivos.

### 10.4. Interfaces de Comunicación
* **Protocolo de Transporte:** HTTPS (Hypertext Transfer Protocol Secure) sobre TLS 1.3 para peticiones externas opcionales.
* **Integración con Gemini API:** Endpoint REST `https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent`, utilizando JSON codificado en UTF-8 como formato de intercambio con autenticación por Bearer Token en encabezado HTTP.
* **I/O Local:** Transferencias de flujo de datos asíncronas entre la aplicación y el almacenamiento privado local (`getApplicationDocumentsDirectory()`) sin exposición pública no controlada.

---

# 11. Requerimientos No Funcionales (RNF)

| Identificador | Categoría | Requisito No Funcional | Criterio de Medición / Aceptación |
| :---: | :--- | :--- | :--- |
| **RNF-001** | **Rendimiento (Propuesto)** | El motor de búsqueda RAG local debe procesar la consulta y retornar la respuesta pedagógica en un tiempo inferior a **`1.5 segundos`** en dispositivos con 3 GB de RAM o superior (Meta de desempeño). | Tiempo cronometrado en dispositivo objetivo (Requisito propuesto pendiente de profiling). |
| **RNF-002** | **Seguridad de Datos** | La aplicación debe proteger los datos personales de estudiantes y docentes de acuerdo con la **Ley 81 de 2019** de la República de Panamá. No debe transmitir datos de calificaciones a servidores externos no autorizados. | Almacenamiento local restringido al sandbox de la aplicación en Android. |
| **RNF-003** | **Usabilidad** | La interfaz debe presentar una curva de aprendizaje intuitiva para adolescentes de 15 a 17 años, permitiendo iniciar una lectura o consultar al Historiador IA en menos de **`3 toques`** desde la pantalla principal. | Validación heurística de usabilidad en pruebas con usuarios. |
| **RNF-004** | **Accesibilidad (Propuesto)** | La aplicación se diseñará siguiendo las directrices de accesibilidad digital inspiradas en **WCAG 2.1 nivel AA**, ofreciendo contrastes cromáticos superiores a 4.5:1 y narración por voz completa (Meta de diseño). | Revisión de contrastes y legibilidad tipográfica (Pendiente de certificación formal). |
| **RNF-005** | **Confiabilidad** | El software debe garantizar la operatividad de los contenidos históricos base y el motor RAG local en un entorno **100% desconectado de Internet** (*offline-first*). | Verificación de ejecución con modo avión activo en el dispositivo. |
| **RNF-006** | **Mantenibilidad** | El código fuente debe estructurarse conforme a una arquitectura modular en capas (`screens/`, `services/`, `models/`, `widgets/`), obteniendo cero advertencias en `flutter analyze`. | Inspección con linter oficial (`flutter_lints`). Cumplimiento verificado (0 issues). |
| **RNF-007** | **Compatibilidad** | La aplicación debe ser compatible con versiones de Android desde API 24 (Android 7.0) hasta API 36 (Android 16), ejecutándose sobre arquitecturas `arm64-v8a`, `armeabi-v7a` y `x86_64`. | Binarios nativos verificados dentro del APK generado. |
| **RNF-008** | **Integridad Transaccional** | Las operaciones de guardado de evaluaciones deben prevenir inconsistencias de concurrencia y no dejar la lista en memoria corrupta si falla la escritura en disco. | Resolución requerida para el defecto detectado en prueba 15 de evaluaciones. |
| **RNF-009** | **Robustez de Fallback** | Ante fallos de red hacia APIs externas, el sistema debe efectuar la conmutación al generador pedagógico local en menos de **`500 milisegundos`** tras expirar el timeout. | Manejo transparente en bloque `catch (_)` de `AIService`. |
| **RNF-010** | **Capacidad de Almacenamiento** | El tamaño total del paquete de distribución compilado en modo lanzamiento (APK Release) no debe exceder los **`60 MB`**, incluyendo el corpus documental pre-indexado. | Tamaño de APK optimizado con split por ABI. |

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

"@

[System.IO.File]::AppendAllText($mdPath, $p2, [System.Text.Encoding]::UTF8)
Write-Host "Parte 2 completada exitosamente."
