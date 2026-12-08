import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart' as rive;
import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/gen/assets.gen.dart';
import 'package:zerotwoone_trade/ui/atoms/app_icon.dart';

enum StatusAnimation { pending, success, failure }

/// Order status animation (Rive), with a static icon fallback when the Rive
/// runtime is unavailable, the file fails to load, or the user has reduced
/// motion enabled.
class AppStatusAnimation extends StatefulWidget {
  const AppStatusAnimation({required this.status, this.size = 120, super.key});

  final StatusAnimation status;
  final double size;

  /// Set at startup once the native Rive runtime has initialised.
  static bool runtimeReady = false;

  @override
  State<AppStatusAnimation> createState() => _AppStatusAnimationState();
}

class _AppStatusAnimationState extends State<AppStatusAnimation> {
  rive.FileLoader? _loader;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _createLoader();
  }

  @override
  void didUpdateWidget(AppStatusAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.status != widget.status) {
      _loader?.dispose();
      _failed = false;
      _createLoader();
    }
  }

  void _createLoader() {
    _loader = AppStatusAnimation.runtimeReady
        ? rive.FileLoader.fromAsset(
            _asset(widget.status),
            riveFactory: rive.Factory.rive,
          )
        : null;
  }

  @override
  void dispose() {
    _loader?.dispose();
    super.dispose();
  }

  static String _asset(StatusAnimation status) => switch (status) {
    StatusAnimation.pending => Assets.animations.rive.orderPending.path,
    StatusAnimation.success => Assets.animations.rive.orderSuccess.path,
    StatusAnimation.failure => Assets.animations.rive.orderFailure.path,
  };

  @override
  Widget build(BuildContext context) {
    final loader = _loader;
    final fallback = _Fallback(status: widget.status, size: widget.size);
    final useFallback =
        loader == null || _failed || MediaQuery.disableAnimationsOf(context);
    return SizedBox.square(
      dimension: widget.size,
      child: useFallback
          ? fallback
          : rive.RiveWidgetBuilder(
              fileLoader: loader,
              onFailed: (_, _) {
                if (mounted) setState(() => _failed = true);
              },
              builder: (context, state) => switch (state) {
                rive.RiveLoaded(:final controller) => rive.RiveWidget(
                  controller: controller,
                ),
                rive.RiveFailed() => fallback,
                rive.RiveLoading() => const SizedBox.shrink(),
              },
            ),
    );
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback({required this.status, required this.size});

  final StatusAnimation status;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (icon, color) = switch (status) {
      StatusAnimation.pending => (AppIcons.pending, colors.textSecondary),
      StatusAnimation.success => (AppIcons.success, colors.gain),
      StatusAnimation.failure => (AppIcons.failure, colors.loss),
    };
    return Center(
      child: AppIcon(icon, size: size * 0.5, color: color),
    );
  }
}
