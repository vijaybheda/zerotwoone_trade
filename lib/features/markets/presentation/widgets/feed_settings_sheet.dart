import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zerotwoone_trade/core/constants/app_config.dart';
import 'package:zerotwoone_trade/core/constants/app_strings.dart';
import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:zerotwoone_trade/core/theme/app_typography.dart';
import 'package:zerotwoone_trade/shared/market/bloc/market_bloc.dart';
import 'package:zerotwoone_trade/shared/market/models/market_snapshot.dart';
import 'package:zerotwoone_trade/ui/atoms/app_icon.dart';
import 'package:zerotwoone_trade/ui/atoms/live_dot.dart';
import 'package:zerotwoone_trade/ui/molecules/segmented_toggle.dart';

typedef _FeedView = ({FeedConfig config, double measured, int symbols});

_FeedView? _select(MarketState state) => switch (state) {
  MarketLive(:final snapshot) => (
    config: snapshot.config,
    measured: snapshot.measuredTicksPerSecond,
    symbols: snapshot.quotes.length,
  ),
  _ => null,
};

/// Live/paused pill with the measured feed rate; opens [FeedSettingsSheet].
class FeedStatusChip extends StatelessWidget {
  const FeedStatusChip({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return BlocSelector<MarketBloc, MarketState, _FeedView?>(
      selector: _select,
      builder: (context, feed) {
        if (feed == null) return const SizedBox.shrink();
        final live = !feed.config.isPaused;
        return Material(
          color: colors.surfaceMuted,
          shape: const StadiumBorder(),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () => FeedSettingsSheet.show(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs + 2,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LiveDot(isLive: live),
                  if (live) ...[
                    const SizedBox(width: AppSpacing.xs + 2),
                    Text(
                      AppStrings.feedRateShort(feed.measured),
                      style: AppTypography.ticker(
                        size: 11,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Tick-rate selector, pause/resume and the measured rate.
class FeedSettingsSheet extends StatelessWidget {
  const FeedSettingsSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => BlocProvider.value(
      value: context.read<MarketBloc>(),
      child: const FeedSettingsSheet(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = context.colors;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: BlocSelector<MarketBloc, MarketState, _FeedView?>(
          selector: _select,
          builder: (context, feed) {
            if (feed == null) return const SizedBox.shrink();
            final bloc = context.read<MarketBloc>();
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(AppStrings.feedSettings, style: text.titleLarge),
                const SizedBox(height: AppSpacing.lg),
                Text(AppStrings.feedSpeed, style: text.titleSmall),
                Text(AppStrings.feedSpeedHint, style: text.bodySmall),
                const SizedBox(height: AppSpacing.md),
                SegmentedToggle<double>(
                  selected: feed.config.ticksPerSecond,
                  onChanged: (rate) => bloc.add(MarketTickRateChanged(rate)),
                  options: [
                    for (final rate in AppConfig.tickRateOptions)
                      SegmentOption(
                        value: rate,
                        label: AppStrings.ticksOption(rate),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    AppIcon(AppIcons.speed, color: colors.textSecondary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        AppStrings.measuredLine(feed.measured, feed.symbols),
                        style: AppTypography.ticker(
                          size: 12,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                OutlinedButton.icon(
                  onPressed: () => bloc.add(
                    feed.config.isPaused
                        ? const MarketResumed()
                        : const MarketPaused(),
                  ),
                  icon: AppIcon(
                    feed.config.isPaused ? AppIcons.play : AppIcons.pause,
                  ),
                  label: Text(
                    feed.config.isPaused
                        ? AppStrings.resumeFeed
                        : AppStrings.pauseFeed,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
