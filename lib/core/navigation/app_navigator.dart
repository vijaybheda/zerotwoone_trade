import 'package:material_ui/material_ui.dart';

/// Thin wrapper over [Navigator] so screens push widgets, not route objects,
/// and every screen transition uses the same route type.
extension AppNavigator on BuildContext {
  Future<T?> pushScreen<T>(Widget screen) =>
      Navigator.of(this).push<T>(MaterialPageRoute(builder: (_) => screen));

  Future<T?> replaceScreen<T>(Widget screen) =>
      Navigator.of(this).pushReplacement<T, void>(
        MaterialPageRoute(builder: (_) => screen),
      );

  void popScreen<T>([T? result]) => Navigator.of(this).pop<T>(result);

  void popToRoot() => Navigator.of(this).popUntil((route) => route.isFirst);
}
