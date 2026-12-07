import 'package:shared_preferences/shared_preferences.dart';
import 'api/api_client.dart';

/// Servicio responsable de la persistencia local y sincronización remota del progreso de lectura.
class ProgressService {
  static final ProgressService _instance = ProgressService._internal();
  factory ProgressService() => _instance;
  ProgressService._internal();

  static const String _viewedKeyPrefix = 'contemporanea_viewed_';
  static const String _lastOpenedKey = 'contemporanea_last_opened';
  static const String _pdfPageKeyPrefix = 'contemporanea_pdf_page_';

  final ApiClient _api = ApiClient();

  /// Sincroniza el progreso almacenado en PostgreSQL hacia el caché local.
  Future<void> syncFromBackend() async {
    if (!_api.isBackendAvailable || !_api.hasToken) return;
    try {
      final data = await _api.get('/api/progress/reading');
      if (data is List) {
        final prefs = await SharedPreferences.getInstance();
        final currentViewed = await getViewedMaterialIds();
        String? latestDocId;

        for (final item in data) {
          if (item is Map<String, dynamic>) {
            final docId = item['documentId'] as String?;
            if (docId == null || docId.isEmpty) continue;
            if (item['isViewed'] == true) {
              currentViewed.add(docId);
            }
            final page = (item['lastPdfPage'] as num?)?.toInt();
            if (page != null && page >= 1) {
              await prefs.setInt('$_pdfPageKeyPrefix$docId', page);
            }
            latestDocId ??= docId;
          }
        }
        await prefs.setStringList('${_viewedKeyPrefix}ids', currentViewed.toList());
        if (latestDocId != null && prefs.getString(_lastOpenedKey) == null) {
          await prefs.setString(_lastOpenedKey, latestDocId);
        }
      }
    } catch (_) {
      // Mantiene datos locales sin errores si está offline
    }
  }

  /// Obtiene el conjunto de IDs de materiales marcados como vistos.
  Future<Set<String>> getViewedMaterialIds() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? viewedList = prefs.getStringList('${_viewedKeyPrefix}ids');
    return viewedList != null ? viewedList.toSet() : <String>{};
  }

  /// Marca un material como visto de forma persistente (local + PostgreSQL).
  Future<void> markMaterialAsViewed(String materialId) async {
    final prefs = await SharedPreferences.getInstance();
    final set = await getViewedMaterialIds();
    set.add(materialId);
    await prefs.setStringList('${_viewedKeyPrefix}ids', set.toList());

    final lastPage = prefs.getInt('$_pdfPageKeyPrefix$materialId') ?? 1;
    await _syncReadingProgressRemote(
      documentId: materialId,
      isViewed: true,
      lastPdfPage: lastPage,
    );
  }

  /// Obtiene el ID del último material abierto.
  Future<String?> getLastOpenedMaterialId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastOpenedKey);
  }

  /// Guarda el ID del último material abierto.
  Future<void> setLastOpenedMaterialId(String materialId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastOpenedKey, materialId);
  }

  /// Obtiene la última página leída de un PDF (1-based index por defecto 1).
  Future<int> getPdfLastPage(String materialId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('$_pdfPageKeyPrefix$materialId') ?? 1;
  }

  /// Guarda la última página leída de un PDF (local + PostgreSQL).
  Future<void> setPdfLastPage(String materialId, int page) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('$_pdfPageKeyPrefix$materialId', page);

    final viewed = (await getViewedMaterialIds()).contains(materialId);
    await _syncReadingProgressRemote(
      documentId: materialId,
      isViewed: viewed,
      lastPdfPage: page,
    );
  }

  /// Limpia el progreso local.
  Future<void> resetProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('${_viewedKeyPrefix}ids');
    await prefs.remove(_lastOpenedKey);
  }

  Future<void> _syncReadingProgressRemote({
    required String documentId,
    required bool isViewed,
    required int lastPdfPage,
  }) async {
    if (!_api.isBackendAvailable || !_api.hasToken) return;
    try {
      await _api.put('/api/progress/reading', body: {
        'documentId': documentId,
        'isViewed': isViewed,
        'lastPdfPage': lastPdfPage < 1 ? 1 : lastPdfPage,
      });
    } catch (_) {}
  }
}
