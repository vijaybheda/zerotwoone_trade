import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zerotwoone_trade/core/constants/app_assets.dart';
import 'package:zerotwoone_trade/core/constants/app_config.dart';
import 'package:zerotwoone_trade/core/constants/app_strings.dart';
import 'package:zerotwoone_trade/core/images/image_cache_service.dart';
import 'package:zerotwoone_trade/core/logging/app_logger.dart';
import 'package:zerotwoone_trade/core/navigation/app_navigator.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:zerotwoone_trade/features/markets/presentation/widgets/feed_settings_sheet.dart';
import 'package:zerotwoone_trade/shared/portfolio/repositories/portfolio_repository.dart';
import 'package:zerotwoone_trade/shared/settings/theme_cubit.dart';
import 'package:zerotwoone_trade/ui/atoms/app_icon.dart';
import 'package:zerotwoone_trade/ui/molecules/page_header.dart';
import 'package:zerotwoone_trade/ui/molecules/segmented_toggle.dart';
import 'package:zerotwoone_trade/ui/organisms/confirm_dialog.dart';
import 'package:zerotwoone_trade/ui/organisms/settings_group.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _clearCache(BuildContext context) async {
    await ImageCacheService.clear();
    if (context.mounted) _snack(context, AppStrings.imageCacheCleared);
  }

  Future<void> _resetPortfolio(BuildContext context) async {
    final portfolio = context.read<PortfolioRepository>();
    final confirmed = await showConfirmDialog(
      context,
      title: AppStrings.resetPortfolio,
      message: AppStrings.resetPortfolioConfirm,
      confirmLabel: AppStrings.resetPortfolio,
      destructive: true,
    );
    if (!confirmed) return;
    try {
      await portfolio.reset();
      if (context.mounted) _snack(context, AppStrings.portfolioReset);
    } on Object catch (error, stack) {
      AppLogger.error('Portfolio reset failed', error, stack);
      if (context.mounted) _snack(context, AppStrings.resetFailed);
    }
  }

  Future<void> _simulateCorruption(BuildContext context) async {
    await context.read<PortfolioRepository>().debugCorrupt();
    if (context.mounted) _snack(context, AppStrings.corruptionArmed);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.popScreen<void>(),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const AppIcon(AppIcons.back),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          const PageHeader(title: AppStrings.settings),
          SettingsGroup(
            label: AppStrings.appearance,
            children: [
              SettingsTile(
                icon: AppIcons.theme,
                title: AppStrings.theme,
                below: BlocBuilder<ThemeCubit, ThemeMode>(
                  builder: (context, mode) => SegmentedToggle<ThemeMode>(
                    selected: mode,
                    onChanged: context.read<ThemeCubit>().select,
                    options: const [
                      SegmentOption(
                        value: ThemeMode.system,
                        label: AppStrings.themeSystem,
                      ),
                      SegmentOption(
                        value: ThemeMode.light,
                        label: AppStrings.themeLight,
                      ),
                      SegmentOption(
                        value: ThemeMode.dark,
                        label: AppStrings.themeDark,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SettingsGroup(
            label: AppStrings.market,
            children: [
              SettingsTile(
                icon: AppIcons.speed,
                title: AppStrings.feedSettings,
                subtitle: AppStrings.feedSpeedHint,
                onTap: () => FeedSettingsSheet.show(context),
              ),
            ],
          ),
          SettingsGroup(
            label: AppStrings.data,
            children: [
              SettingsTile(
                icon: AppIcons.image,
                title: AppStrings.clearImageCache,
                subtitle: AppStrings.clearImageCacheHint,
                onTap: () => _clearCache(context),
              ),
              SettingsTile(
                icon: AppIcons.reset,
                title: AppStrings.resetPortfolio,
                subtitle: AppStrings.resetPortfolioHint,
                destructive: true,
                onTap: () => _resetPortfolio(context),
              ),
              if (kDebugMode)
                SettingsTile(
                  icon: AppIcons.bug,
                  title: AppStrings.simulateCorruption,
                  subtitle: AppStrings.simulateCorruptionHint,
                  onTap: () => _simulateCorruption(context),
                ),
            ],
          ),
          SettingsGroup(
            label: AppStrings.about,
            children: [
              SettingsTile(
                icon: AppIcons.licenses,
                title: AppStrings.licenses,
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: AppStrings.appName,
                  applicationVersion: AppConfig.appVersion,
                  applicationIcon: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Image.asset(AppAssets.logo, width: 48, height: 48),
                  ),
                ),
              ),
              const SettingsTile(
                icon: AppIcons.version,
                title: AppStrings.version,
                subtitle: AppConfig.appVersion,
              ),
            ],
          ),
          Padding(
            padding: AppSpacing.page,
            child: Text(
              AppStrings.brandAttribution,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
