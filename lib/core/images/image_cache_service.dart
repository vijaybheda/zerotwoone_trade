import 'package:fast_cached_network_image/fast_cached_network_image.dart';
import 'package:path_provider/path_provider.dart';
import 'package:zerotwoone_trade/core/constants/app_config.dart';
import 'package:zerotwoone_trade/core/logging/app_logger.dart';

/// Owns the on-disk logo cache. The only file besides `AppNetworkImage` that
/// knows which caching package is used.
abstract final class ImageCacheService {
  static bool _ready = false;

  /// Whether the persistent cache initialised. When it did not, images still
  /// load straight from the network, just without the disk cache.
  static bool get isReady => _ready;

  static Future<void> init() async {
    try {
      final support = await getApplicationSupportDirectory();
      await FastCachedImageConfig.init(
        subDir: '${support.path}/${AppConfig.imageCacheDirectory}',
        clearCacheAfter: AppConfig.imageCacheRetention,
      );
      _ready = true;
    } on Object catch (error, stack) {
      AppLogger.error('Image cache unavailable', error, stack);
      _ready = false;
    }
  }

  static Future<void> clear() async {
    if (!_ready) return;
    await FastCachedImageConfig.clearAllCachedImages(showLog: false);
  }
}
