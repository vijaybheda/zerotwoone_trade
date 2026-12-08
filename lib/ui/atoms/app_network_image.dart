import 'package:fast_cached_network_image/fast_cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zerotwoone_trade/core/images/image_cache_service.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';

/// A square network image with explicit loading and error states.
///
/// * `url == null` shows [placeholder] immediately (no request).
/// * While loading, [placeholder] is shown with a thin progress ring.
/// * On any error, [placeholder] stays; errors never surface as broken UI.
///
/// Decodes at the rendered pixel size, so 160 px logos shown at 36 px do not
/// occupy full-size bitmaps in memory.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    required this.url,
    required this.size,
    required this.placeholder,
    this.borderRadius,
    this.semanticLabel,
    super.key,
  });

  final Uri? url;
  final double size;
  final WidgetBuilder placeholder;
  final BorderRadius? borderRadius;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    final child = url == null
        ? placeholder(context)
        : _image(context, url.toString());
    return SizedBox.square(
      dimension: size,
      child: borderRadius == null
          ? child
          : ClipRRect(borderRadius: borderRadius!, child: child),
    );
  }

  Widget _image(BuildContext context, String url) {
    final pixels = (size * MediaQuery.devicePixelRatioOf(context)).round();
    if (ImageCacheService.isReady) {
      return FastCachedImage(
        url: url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: pixels,
        cacheHeight: pixels,
        fadeInDuration: AppDurations.imageFade,
        semanticLabel: semanticLabel,
        showErrorLog: false,
        loadingBuilder: (context, progress) => _Loading(
          progress: progress.isDownloading ? progress.progressPercentage : null,
          child: placeholder(context),
        ),
        errorBuilder: (context, _, _) => placeholder(context),
      );
    }
    return Image.network(
      url,
      width: size,
      height: size,
      fit: BoxFit.cover,
      cacheWidth: pixels,
      cacheHeight: pixels,
      semanticLabel: semanticLabel,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        return AnimatedSwitcher(
          duration: AppDurations.imageFade,
          child: frame == null ? placeholder(context) : child,
        );
      },
      errorBuilder: (context, _, _) => placeholder(context),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading({required this.progress, required this.child});

  final ValueNotifier<double>? progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final progress = this.progress;
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        if (progress != null)
          ValueListenableBuilder<double>(
            valueListenable: progress,
            builder: (context, value, _) => CircularProgressIndicator(
              value: value > 0 && value < 1 ? value : null,
              strokeWidth: 1.5,
            ),
          ),
      ],
    );
  }
}
