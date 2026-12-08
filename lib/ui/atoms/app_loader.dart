import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zerotwoone_trade/core/constants/app_assets.dart';
import 'package:zerotwoone_trade/core/constants/app_strings.dart';

/// Full-screen first-load indicator. Never used per row or per tick.
class AppLoader extends StatelessWidget {
  const AppLoader({this.size = 96, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = SizedBox.square(
      dimension: size / 3,
      child: const CircularProgressIndicator(strokeWidth: 2),
    );
    return Semantics(
      label: AppStrings.loading,
      child: SizedBox.square(
        dimension: size,
        child: Center(
          child: MediaQuery.disableAnimationsOf(context)
              ? fallback
              : Lottie.asset(
                  AppAssets.loader,
                  width: size,
                  height: size,
                  errorBuilder: (context, _, _) => fallback,
                ),
        ),
      ),
    );
  }
}
