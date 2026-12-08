import 'package:flutter/widgets.dart';

abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  static const double quoteRowHeight = 64;
  static const double moverCardWidth = 156;
  static const double moverCardHeight = 108;
  static const double avatarSize = 36;
  static const double avatarSizeLarge = 48;
  static const double iconSize = 20;
  static const double iconSizeSmall = 16;
  static const double iconTileSize = 40;
  static const double tabUnderline = 2;
  static const double hairline = 1;
  static const double maxContentWidth = 640;
  static const double statusAnimationSize = 120;
  static const double illustrationSize = 140;

  static const EdgeInsets page = EdgeInsets.symmetric(horizontal: lg);
  static const EdgeInsets card = EdgeInsets.all(lg);
  static const EdgeInsets row = EdgeInsets.symmetric(
    horizontal: lg,
    vertical: md,
  );
}

abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 10;
  static const double lg = 16;
  static const double pill = 999;

  static const BorderRadius small = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius medium = BorderRadius.all(Radius.circular(md));
  static const BorderRadius large = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius pillRadius = BorderRadius.all(
    Radius.circular(pill),
  );
}

abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
  static const Duration priceFlash = Duration(milliseconds: 350);
  static const Duration imageFade = Duration(milliseconds: 150);
  static const Duration undoWindow = Duration(seconds: 4);
}
