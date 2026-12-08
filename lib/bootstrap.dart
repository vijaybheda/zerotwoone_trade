import 'dart:async';

import 'package:zerotwoone_trade/app/app.dart';
import 'package:zerotwoone_trade/app/app_bloc_observer.dart';
import 'package:zerotwoone_trade/app/app_dependencies.dart';
import 'package:zerotwoone_trade/core/constants/app_assets.dart';
import 'package:zerotwoone_trade/core/images/image_cache_service.dart';
import 'package:zerotwoone_trade/core/logging/app_logger.dart';
import 'package:zerotwoone_trade/ui/atoms/app_status_animation.dart';
import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart' as rive;

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    AppLogger.error('Flutter error', details.exception, details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.error('Uncaught error', error, stack);
    return true;
  };
  if (kDebugMode) Bloc.observer = const AppBlocObserver();

  LicenseRegistry.addLicense(_bundledLicenses);

  final results = await Future.wait([
    _initRive(),
    ImageCacheService.init().then((_) => true),
  ]);
  AppStatusAnimation.runtimeReady = results.first;

  final dependencies = await AppDependencies.create();
  runApp(App(dependencies: dependencies));
}

Future<bool> _initRive() async {
  try {
    return await rive.RiveNative.init();
  } on Object catch (error, stack) {
    AppLogger.error('Rive unavailable, using static fallbacks', error, stack);
    return false;
  }
}

Stream<LicenseEntry> _bundledLicenses() async* {
  final manrope = await rootBundle.loadString(AppAssets.manropeLicense);
  yield LicenseEntryWithLineBreaks(['Manrope'], manrope);
  final dejaVu = await rootBundle.loadString(AppAssets.dejaVuLicense);
  yield LicenseEntryWithLineBreaks(['DejaVu Sans Mono'], dejaVu);
}
