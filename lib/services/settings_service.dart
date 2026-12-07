import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../app/app.dart';
import 'api/api_client.dart';
import 'tts_service.dart';

/// Modelo local y remoto para preferencias del usuario (`user_settings` en PostgreSQL).
class UserSettingsData {
  final bool notificationsEnabled;
  final bool autoDownloadWifi;
  final bool darkMode;
  final bool ttsEnabled;
  final String ttsVoice;
  final String textSize;

  const UserSettingsData({
    this.notificationsEnabled = true,
    this.autoDownloadWifi = true,
    this.darkMode = false,
    this.ttsEnabled = true,
    this.ttsVoice = 'Español panameño',
    this.textSize = 'Normal',
  });

  factory UserSettingsData.fromJson(Map<String, dynamic> json) {
    return UserSettingsData(
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      autoDownloadWifi: json['autoDownloadWifi'] as bool? ?? true,
      darkMode: json['darkMode'] as bool? ?? false,
      ttsEnabled: json['ttsEnabled'] as bool? ?? true,
      ttsVoice: json['ttsVoice'] as String? ?? 'Español panameño',
      textSize: json['textSize'] as String? ?? 'Normal',
    );
  }

  Map<String, dynamic> toJson() => {
        'notificationsEnabled': notificationsEnabled,
        'autoDownloadWifi': autoDownloadWifi,
        'darkMode': darkMode,
        'ttsEnabled': ttsEnabled,
        'ttsVoice': ttsVoice,
        'textSize': textSize,
      };

  UserSettingsData copyWith({
    bool? notificationsEnabled,
    bool? autoDownloadWifi,
    bool? darkMode,
    bool? ttsEnabled,
    String? ttsVoice,
    String? textSize,
  }) {
    return UserSettingsData(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      autoDownloadWifi: autoDownloadWifi ?? this.autoDownloadWifi,
      darkMode: darkMode ?? this.darkMode,
      ttsEnabled: ttsEnabled ?? this.ttsEnabled,
      ttsVoice: ttsVoice ?? this.ttsVoice,
      textSize: textSize ?? this.textSize,
    );
  }
}

/// Servicio centralizado de configuraciones con persistencia offline (`SharedPreferences`)
/// y sincronización segura con PostgreSQL vía `GET/PUT /api/settings`.
class SettingsService {
  static final SettingsService _instance = SettingsService._internal();
  factory SettingsService() => _instance;
  SettingsService._internal();

  static const String _storageKey = 'ph_user_settings_v1';

  final ApiClient _api = ApiClient();
  UserSettingsData _current = const UserSettingsData();
  bool _isLoaded = false;

  UserSettingsData get current => _current;

  Future<UserSettingsData> loadSettings({bool fetchRemote = true}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        _current = UserSettingsData.fromJson(
            jsonDecode(raw) as Map<String, dynamic>);
      }
    } catch (_) {}

    if (fetchRemote && _api.isBackendAvailable && _api.hasToken) {
      try {
        final data = await _api.get('/api/settings');
        if (data is Map<String, dynamic>) {
          _current = UserSettingsData.fromJson(data);
          await _persistLocally(_current);
        }
      } catch (_) {
        // Mantener copia local si no hay red
      }
    }

    _applyToApp(_current);
    _isLoaded = true;
    return _current;
  }

  Future<void> applyRemoteSettings(Map<String, dynamic> json) async {
    _current = UserSettingsData.fromJson(json);
    await _persistLocally(_current);
    _applyToApp(_current);
    _isLoaded = true;
  }

  Future<UserSettingsData> updateSettings(UserSettingsData updated) async {
    if (!_isLoaded) {
      await loadSettings(fetchRemote: false);
    }
    _current = updated;
    await _persistLocally(updated);
    _applyToApp(updated);

    if (_api.isBackendAvailable && _api.hasToken) {
      try {
        final remote = await _api.put('/api/settings', body: updated.toJson());
        if (remote is Map<String, dynamic>) {
          _current = UserSettingsData.fromJson(remote);
          await _persistLocally(_current);
        }
      } catch (_) {
        // Conserva actualización offline si no hay conexión
      }
    }
    return _current;
  }

  Future<void> _persistLocally(UserSettingsData data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(data.toJson()));
    } catch (_) {}
  }

  void _applyToApp(UserSettingsData data) {
    PanamaHistoricaApp.themeNotifier.value =
        data.darkMode ? ThemeMode.dark : ThemeMode.light;
    final tts = TTSService();
    tts.toggleTTS(data.ttsEnabled);
    tts.setVoice(data.ttsVoice);
    tts.setTextSize(data.textSize);
  }
}
