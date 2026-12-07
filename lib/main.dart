import 'package:flutter/material.dart';
import 'app/app.dart';
import 'services/api/api_config.dart';
import 'services/settings_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ApiConfig.loadSavedBaseUrl();
  SettingsService().loadSettings(fetchRemote: false);
  runApp(const PanamaHistoricaApp());
}
