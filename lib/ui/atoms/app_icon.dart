import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The app's icon vocabulary. Screens refer to intent (`AppIcons.orders`),
/// never to a glyph set, so swapping icon families is a one-file change.
abstract final class AppIcons {
  static const IconData watchlist = LucideIcons.bookmark;
  static const IconData watchlisted = LucideIcons.bookmarkCheck;
  static const IconData markets = LucideIcons.chartCandlestick;
  static const IconData holdings = LucideIcons.briefcase;
  static const IconData orders = LucideIcons.receipt;
  static const IconData settings = LucideIcons.settings;
  static const IconData add = LucideIcons.plus;
  static const IconData search = LucideIcons.search;
  static const IconData clear = LucideIcons.x;
  static const IconData close = LucideIcons.x;
  static const IconData back = LucideIcons.arrowLeft;
  static const IconData drag = LucideIcons.gripVertical;
  static const IconData rename = LucideIcons.pencil;
  static const IconData delete = LucideIcons.trash2;
  static const IconData more = LucideIcons.ellipsisVertical;
  static const IconData up = LucideIcons.arrowUpRight;
  static const IconData down = LucideIcons.arrowDownRight;
  static const IconData check = LucideIcons.check;
  static const IconData success = LucideIcons.circleCheck;
  static const IconData failure = LucideIcons.circleX;
  static const IconData pending = LucideIcons.loader;
  static const IconData info = LucideIcons.info;
  static const IconData error = LucideIcons.circleAlert;
  static const IconData theme = LucideIcons.palette;
  static const IconData speed = LucideIcons.gauge;
  static const IconData pause = LucideIcons.pause;
  static const IconData play = LucideIcons.play;
  static const IconData image = LucideIcons.imageOff;
  static const IconData reset = LucideIcons.rotateCcw;
  static const IconData bug = LucideIcons.bug;
  static const IconData licenses = LucideIcons.scrollText;
  static const IconData version = LucideIcons.tag;
  static const IconData chevron = LucideIcons.chevronRight;
  static const IconData wallet = LucideIcons.wallet;
}

class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    this.size = AppSpacing.iconSize,
    this.color,
    this.semanticLabel,
    super.key,
  });

  final IconData icon;
  final double size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Icon(
    icon,
    size: size,
    color: color ?? context.colors.textPrimary,
    semanticLabel: semanticLabel,
  );
}
