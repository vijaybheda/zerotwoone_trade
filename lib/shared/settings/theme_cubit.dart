import 'package:bloc/bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zerotwoone_trade/shared/settings/settings_repository.dart';

/// Light, dark or follow-the-system, persisted across launches.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._settings) : super(_settings.current.themeMode);

  final SettingsRepository _settings;

  Future<void> select(ThemeMode mode) async {
    if (mode == state) return;
    emit(mode);
    await _settings.save(_settings.current.copyWith(themeMode: mode));
  }
}
