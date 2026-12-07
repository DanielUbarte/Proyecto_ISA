# build_md_part3.ps1
# Secciones 15 a 19 y Cuadros Consolidados
$ErrorActionPreference = "Stop"
$mdPath = "c:\Users\Daniel Ubarte\Documents\Proyecto_ISA\docs\DOCUMENTO_VISION_REQUERIMIENTOS_ARQUITECTURA_PANAMA_HISTORICA.md"

$p3 = @"

---

# 15. Descripción Global del Producto (Perspectiva y Costos)

### 15.1. Perspectiva del Producto
Panamá Histórica se posiciona como una aplicación móvil autónoma (*stand-alone*) dentro del ecosistema educativo nacional. Aunque en su versión actual opera con almacenamiento local desacoplado, su arquitectura cliente en Flutter está diseñada para integrarse en etapas posteriores con los sistemas de gestión escolar del Ministerio de Educación (MEDUCA) mediante APIs REST estandarizadas.

### 15.2. Resumen de Características Técnicas
* **Arquitectura de Software:** Arquitectura limpia modular en capas (Presentación, Control/Servicios, Dominio/Modelos y Recursos Locales).
* **Procesamiento de Lenguaje Natural:** Motor RAG híbrido determinista con algoritmo BM25 local, segmentación en chunks de 800 caracteres y citas de fuentes historiográficas.
* **Procesamiento Documental:** Extracción de texto y visualización nativa de archivos PDF mediante `PdfTextExtractor` y `flutter_pdfview`.
* **Accesibilidad Auditiva:** Integración nativa con síntesis de voz en español (`flutter_tts`) desacoplada en barra flotante.
* **Reportería Oficial:** Composición vectorial de documentos PDF institucionales y hojas de cálculo CSV bajo la norma RFC 4180.

### 15.3. Suposiciones y Dependencias
* **Disponibilidad de Dispositivo:** Se asume que el estudiante o docente cuenta con un dispositivo móvil con Android 7.0 (API 24) o superior y al menos 2 GB de memoria RAM.
* **Motor de Voz del Sistema Operativo:** Se asume que el dispositivo cuenta con el motor de síntesis de voz de Google o equivalente instalado con el paquete de idioma español descargado para la operatividad de TTS.
* **Dependencias de Librerías Externas:** El funcionamiento del aplicativo depende de los paquetes oficiales de Flutter declarados en `pubspec.yaml` (`shared_preferences`, `flutter_pdfview`, `flutter_tts`, `syncfusion_flutter_pdf`, `path_provider`, `file_picker`).

### 15.4. Análisis de Costo y Precio

Para garantizar la honestidad técnica, se desglosan los costos reales conocidos diferenciándolos de los rubros pendientes de cotización formal:

| Rubro Presupuestario | Estado del Costo | Detalle Técnico y Fuente Oficial |
| :--- | :---: | :--- |
| **Licenciamiento de Software Base** | **`$0.00 USD`** | Flutter Framework y Dart SDK bajo licencias libres de código abierto (BSD-3). Paquetes comunitarios MIT/BSD sin costo de regalías. |
| **Licenciamiento de Syncfusion PDF** | **`$0.00 USD` (Comunitario)** | Sujeto a Syncfusion Community License para instituciones académicas u organizaciones con ingresos menores a \$1M USD (Fuente: *Syncfusion License Terms*, nov. 2026). |
| **Registro de Publicación en Google Play** | **`$25.00 USD` (Único)** | Tarifa única obligatoria para habilitar la cuenta de desarrollador de Google Play Console (Fuente: *Google Play Console Agreement*, verificado en 2026). |
| **Registro en Apple Developer (Opcional iOS)** | **`$99.00 USD` / año** | Requerido únicamente si la institución decide compilar y distribuir en la App Store para dispositivos iPhone/iPad (Fuente: *Apple Developer Support*, 2026). |
| **Consumo de Gemini API (Nube)** | **Pendiente de Cotización** | Actualmente opera en el Free Tier de prueba. En un despliegue masivo con miles de alumnos concurrentes, se cotizará por millón de tokens procesados en Google Cloud Platform. |
| **Servidor Central de Sincronización** | **Pendiente de Cotización** | Requiere estimación formal de hosting VPS o infraestructura cloud (ej. AWS / GCP / Servidores de MEDUCA) para alojar la base de datos central y backend REST. |
| **Mantenimiento y Soporte de Software** | **Pendiente de Estimación** | Horas-hombre de ingeniería requeridas para resolver los 27 defectos de concurrencia identificados en las pruebas de caja blanca y dar soporte a nuevas versiones de Android. |

---

# 16. Descripción Global del Producto (Características Principales)

### 16.1. Característica Principal 1: Asistente Pedagógico Documental "Historiador IA" con RAG
El Historiador IA constituye el núcleo de innovación didáctica de la aplicación. A diferencia de los chatbots convencionales de inteligencia artificial generativa que responden a partir de conocimientos abiertos en la web con alto riesgo de imprecisión cronológica o alucinación, el Historiador IA implementa una arquitectura **RAG determinista**:
1. **Corpus Autorizado:** Opera sobre fragmentos documentales indexados procedentes de investigaciones primarias de la historia patria panameña.
2. **Evaluación de Umbrales:** Exige una puntuación BM25 mínima de `3.2` y un ratio de cobertura léxica de al menos `0.35`. Si una pregunta no se sustenta en los textos (ej. *"¿Qué ocurrió en la Batalla de Waterloo?"*), el sistema se abstiene de responder.
3. **Citas y Trazabilidad:** Cada respuesta afirmativa incluye tarjetas de referencia que señalan explícitamente el documento fuente, la sección histórica, el número de página y el extracto testimonial de respaldo.

### 16.2. Característica Principal 2: Sistema de Gestión Pedagógica, Evaluación y Reportería Docente
Provee al profesor de Historia de Panamá un entorno móvil integrado para administrar el proceso formativo de sus grupos:
* **Administración de Documentos:** Permite incorporar documentos PDF complementarios desde el teléfono o tableta del profesor, los cuales se procesan y fragmentan en tiempo real para enriquecer el conocimiento del Historiador IA.
* **Registro de Calificaciones:** Formulario modal para registrar evaluaciones con escala oficial (0-100 pts) y asignación automática del nivel de desempeño oficial de MEDUCA.
* **Exportación Oficial:** Generación instantánea de actas académicas en formato PDF vectorizado (con membrete institucional y métricas de aprobación) y hojas de cálculo CSV estructuradas bajo la norma RFC 4180 compatibles con Microsoft Excel.

#### 16.2.1. Subcaracterística: Motor de Analíticas Académicas y Detección de Alumnos en Riesgo
Algoritmo en memoria implementado en `EvaluationStorageService` que computa el promedio grupal, la desviación estándar, la tasa de aprobación porcentual y compila un reporte pedagógico cualitativo que lista automáticamente a los estudiantes que requieren reforzamiento académico inmediato (calificación inferior a 71.0 puntos).

---

# 17. Restricciones

| Categoría | Restricción Técnica / Operativa | Justificación y Evidencia en el Código |
| :--- | :--- | :--- |
| **Exclusión de Realidad Aumentada** | **No se permite Realidad Aumentada (AR).** | Restricción obligatoria de diseño: no se incorporan librerías como Unity, Vuforia, ARCore ni AR Foundation en `pubspec.yaml`. |
| **Persistencia Actual en SharedPreferences** | Almacenamiento no relacional basado en clave-valor. | Toda la persistencia local opera sobre archivos XML privados de Android mediante JSON serializado. No existe un motor SQL transaccional activo en esta versión. |
| **Volatilidad de Indexación Dinámica** | Fragmentos dinámicos solo en memoria RAM. | Los fragmentos generados al cargar un nuevo PDF no se serializan a disco; se pierden al cerrar la aplicación y requieren reindexación. |
| **Directorio Semilla de Alumnos** | Directorio docente opera sobre 5 registros estáticos. | La clase `StudentTrackingService` inicializa una lista fija en memoria sin sincronización con sistemas de matrícula escolar. |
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
* **Dart Style Guide:** Guía oficial de convenciones de nomenclatura (`PascalCase`, `camelCase`, `snake_case`) y formateo de 2 espacios.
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
| **RNF-006** | Mantenibilidad | Arquitectura en capas limpia con 0 advertencias en análisis estático. | Salida de `flutter analyze`. | Conforme verificado (0 issues en 3.3s). |
| **RNF-007** | Compatibilidad | Soporte Android API 24 a 36 en arquitecturas arm64, arm32 y x86_64. | Verificación de binarios en APK. | Conforme verificado en `app-debug.apk`. |
| **RNF-008** | Integridad | Prevención de inconsistencias de concurrencia y Lost Updates. | Aprobación de pruebas de caja blanca. | No conforme (Fallo en pruebas 13 y 15). |
| **RNF-009** | Robustez | Conmutación automática a generador local ante fallos de red en $< 500$ ms. | Manejo de excepciones en `catch (_)`. | Conforme verificado en `AIService`. |
| **RNF-010** | Capacidad | Tamaño de paquete APK de lanzamiento inferior a 60 MB. | Medición de binario compilado. | Conforme en compilación nativa. |

---

#### CUADRO CONSOLIDADO: Reglas de Negocio (RN)

| ID Regla | Nombre de la Regla de Negocio | Condición Lógica / Restricción Aplicada | Ubicación en Código |
| :---: | :--- | :--- | :--- |
| **RN-001** | Aislamiento de Privilegios RBAC | Bloqueo estricto de rutas `/teacher/*` para rol estudiante. | [routes.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/app/routes.dart) |
| **RN-002** | Umbral Mínimo BM25 RAG | Requerir puntuación de corte $\ge 3.2$ para emitir respuesta. | [retrieval_engine.dart:38](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/rag/retrieval_engine.dart#L38) |
| **RN-003** | Cobertura Léxica Mínima RAG | Requerir coincidencia de al menos 35% de términos de la pregunta. | [retrieval_engine.dart:219](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/rag/retrieval_engine.dart#L219) |
| **RN-004** | Política de Abstención Documental | Retornar mensaje oficial de abstención si no hay evidencia fidedigna. | [rag_response_generator.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/rag/rag_response_generator.dart) |
| **RN-005** | Escala Calificaciones MEDUCA | Calificaciones en rango 0.0 a 100.0 pts. Nota de pase $\ge 71.0$. | [academic_evaluation_model.dart:30](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/models/academic_evaluation_model.dart#L30) |
| **RN-006** | Clasificación de Desempeño | Sobresaliente ($\ge 90$), Bueno ($80-89$), Regular ($71-79$), Refuerzo ($< 71$). | [academic_evaluation_model.dart:34](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/models/academic_evaluation_model.dart#L34) |
| **RN-007** | Inmutabilidad de Metadatos | Estampar fecha, docente e institución en reportes generados. | [report_export_service.dart:65](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/report_export_service.dart#L65) |
| **RN-008** | Formato CSV RFC 4180 | Estructuración con delimitador `;` y marca UTF-8 BOM (`\uFEFF`). | [report_export_service.dart:166](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/report_export_service.dart#L166) |
| **RN-009** | Límite de Tamaño Documental | Rechazar carga de archivos PDF mayores a 50 MB en la interfaz. | [teacher_add_document_screen.dart](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/screens/teacher/teacher_add_document_screen.dart) |
| **RN-010** | Validación Correo Institucional | Exigir dominio `@meduca.gob.pa` o registro local para acceso docente. | [auth_service.dart:189](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/auth_service.dart#L189) |
| **RN-011** | Volatilidad de Indexación | Notificar que los fragmentos de nuevos PDFs residen solo en memoria. | [document_indexer_service.dart:14](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/rag/document_indexer_service.dart#L14) |
| **RN-012** | Precedencia de Fallback Offline | Conmutar automáticamente a generador local si la API externa falla. | [ai_service.dart:185](file:///c:/Users/Daniel%20Ubarte/Documents/Proyecto_ISA/lib/services/ai_service.dart#L185) |

"@

[System.IO.File]::AppendAllText($mdPath, $p3, [System.Text.Encoding]::UTF8)
Write-Host "Parte 3 completada exitosamente."
