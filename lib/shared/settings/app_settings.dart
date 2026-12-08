import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zerotwoone_trade/core/constants/app_config.dart';
import 'package:zerotwoone_trade/core/json/json_reader.dart';

class AppSettings extends Equatable {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.ticksPerSecond = AppConfig.defaultTicksPerSecond,
  });

  factory AppSettings.fromJson(JsonReader json) {
    final rate = json.integer('ticksPerSecondTimes100') / 100;
    return AppSettings(
      themeMode: json.enumValue(
        'themeMode',
        ThemeMode.values,
        fallback: ThemeMode.system,
      ),
      ticksPerSecond: AppConfig.tickRateOptions.contains(rate)
          ? rate
          : AppConfig.defaultTicksPerSecond,
    );
  }

  final ThemeMode themeMode;
  final double ticksPerSecond;

  AppSettings copyWith({ThemeMode? themeMode, double? ticksPerSecond}) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        ticksPerSecond: ticksPerSecond ?? this.ticksPerSecond,
      );

  Map<String, Object?> toJson() => {
    'themeMode': themeMode.name,
    'ticksPerSecondTimes100': (ticksPerSecond * 100).round(),
  };

  @override
  List<Object> get props => [themeMode, ticksPerSecond];
}
