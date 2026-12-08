import 'package:zerotwoone_trade/core/json/json_reader.dart';
import 'package:zerotwoone_trade/core/logging/app_logger.dart';
import 'package:zerotwoone_trade/core/storage/document_store.dart';
import 'package:zerotwoone_trade/shared/settings/app_settings.dart';

/// User preferences. Settings are never critical, so any read failure falls
/// back to defaults instead of surfacing an error.
class SettingsRepository {
  SettingsRepository(this._store);

  static const String _document = 'settings.json';

  final DocumentStore _store;
  AppSettings _current = const AppSettings();

  AppSettings get current => _current;

  Future<AppSettings> load() async {
    try {
      final stored = await _store.read(_document);
      if (stored != null) {
        _current = AppSettings.fromJson(JsonReader(stored.payload));
      }
    } on Object catch (error, stack) {
      AppLogger.error('Settings unreadable, using defaults', error, stack);
    }
    return _current;
  }

  Future<void> save(AppSettings settings) async {
    _current = settings;
    try {
      await _store.write(_document, settings.toJson());
    } on Object catch (error, stack) {
      AppLogger.error('Settings not saved', error, stack);
    }
  }
}
