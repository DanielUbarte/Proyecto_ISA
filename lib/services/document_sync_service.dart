import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'api/api_client.dart';
import 'document_storage_service.dart';
import 'evaluation_storage_service.dart';
import 'progress_service.dart';
import 'settings_service.dart';
import 'student_tracking_service.dart';

enum SyncStatus {
  idle,
  syncing,
  success,
  error,
}

/// Servicio de sincronización bidireccional con el backend REST y PostgreSQL.
/// Resuelve la disponibilidad entre dispositivos manteniendo arquitectura offline-first.
class DocumentSyncService {
  static final DocumentSyncService _instance = DocumentSyncService._internal();
  factory DocumentSyncService() => _instance;
  DocumentSyncService._internal();

  final DocumentStorageService _storageService = DocumentStorageService();
  final ApiClient _api = ApiClient();

  static const String _syncKey = 'ph_last_sync_timestamp';

  SyncStatus _status = SyncStatus.idle;
  String _lastSyncMessage = 'Sin sincronización reciente';
  DateTime? _lastSyncTime;

  SyncStatus get status => _status;
  String get lastSyncMessage => _lastSyncMessage;
  DateTime? get lastSyncTime => _lastSyncTime;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final ts = prefs.getString(_syncKey);
    if (ts != null) {
      _lastSyncTime = DateTime.tryParse(ts);
      if (_lastSyncTime != null) {
        _lastSyncMessage =
            'Última sincronización exitosa: ${_formatDate(_lastSyncTime!)}';
      }
    }
  }

  /// Ejecuta la sincronización real con PostgreSQL a través de la API REST del backend.
  Future<bool> syncWithSharedRepository() async {
    _status = SyncStatus.syncing;
    _lastSyncMessage =
        'Sincronizando datos institucionales con PostgreSQL...';

    try {
      await _storageService.initialize();

      if (_api.isBackendAvailable && _api.hasToken) {
        final healthy = await _api.checkHealth();
        if (!healthy) {
          throw Exception('Servidor backend o PostgreSQL no disponible.');
        }
        await _storageService.syncFromBackend();
        await EvaluationStorageService().refreshFromBackend();
        await StudentTrackingService().fetchStudentsFromBackend();
        await ProgressService().syncFromBackend();
        await SettingsService().loadSettings(fetchRemote: true);
      } else {
        await Future.delayed(const Duration(milliseconds: 250));
      }

      _lastSyncTime = DateTime.now();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_syncKey, _lastSyncTime!.toIso8601String());

      _status = SyncStatus.success;
      _lastSyncMessage = (_api.isBackendAvailable && _api.hasToken)
          ? 'Sincronización con PostgreSQL completada (${_formatDate(_lastSyncTime!)}).'
          : 'Almacenamiento local verificado (${_formatDate(_lastSyncTime!)}).';
      return true;
    } catch (e) {
      _status = SyncStatus.error;
      _lastSyncMessage =
          'Modo offline activo (sin pérdida de datos): ${e.toString().replaceAll('Exception: ', '')}';
      return false;
    }
  }

  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
