import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_colors.dart';
import '../../core/design/glass_controls.dart';
import '../../core/design/liquid_glass.dart';
import '../../core/design/platform_capabilities.dart';
import '../../core/services/prayer_service.dart';
import '../../core/theme/app_tokens.dart';
import '../../generated/l10n/app_localizations.dart';
import 'mosques.dart';

/// Lists Muslim places of worship near the prayer location (OSM via Worker).
class NearbyMosquesScreen extends ConsumerWidget {
  const NearbyMosquesScreen({super.key});

  @override
  Widget build(BuildContext ctx, WidgetRef ref) {
    final l10n = AppLocalizations.of(ctx);
    final prayer = ref.watch(prayerProvider);
    final async = ref.watch(nearbyMosquesProvider);

    return Scaffold(
      extendBodyBehindAppBar: PlatformCapabilities.isApple,
      appBar: GlassTopBar(title: l10n.nearbyMosques),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: prayer.times == null
              ? _Message(
                  message: prayer.error ?? l10n.nearbyMosquesNeedLocation,
                  actionLabel: l10n.retry,
                  onAction: () => ref.read(prayerProvider.notifier).load(),
                )
              : async.when(
                  loading: () => const Center(child: AdaptiveSpinner()),
                  error: (_, _) => _Message(
                    message: l10n.nearbyMosquesError,
                    actionLabel: l10n.retry,
                    onAction: () => ref.invalidate(nearbyMosquesProvider),
                  ),
                  data: (mosques) {
                    if (mosques == null) {
                      return const Center(child: AdaptiveSpinner());
                    }
                    if (mosques.isEmpty) {
                      return _Message(message: l10n.nearbyMosquesEmpty);
                    }
                    return ListView(
                      children: [
                        const SizedBox(height: AppSpacing.sm),
                        for (final mosque in mosques)
                          _MosqueTile(mosque: mosque),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            AppSpacing.sm,
                            AppSpacing.lg,
                            AppSpacing.xl,
                          ),
                          child: Text(
                            l10n.nearbyMosquesOsmCredit,
                            textAlign: TextAlign.center,
                            style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                              color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
        ),
      ),
    );
  }
}

class _MosqueTile extends StatelessWidget {
  final Mosque mosque;

  const _MosqueTile({required this.mosque});

  @override
  Widget build(BuildContext ctx) {
    final l10n = AppLocalizations.of(ctx);
    final title = mosque.name ?? l10n.nearbyMosquesUnnamed;
    final distance = mosque.distanceMeters < 1000
        ? l10n.nearbyMosquesDistanceMeters(mosque.distanceMeters)
        : l10n.nearbyMosquesDistanceKm(
            (mosque.distanceMeters / 1000).toStringAsFixed(1),
          );
    return GlassCard(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: PlatformListTile(
        leading: Icon(Icons.mosque, color: AppColors.accentOf(ctx)),
        title: Text(title),
        subtitle: Text(distance),
        trailing: const Icon(Icons.open_in_new),
        onTap: () async {
          final uri = mosqueMapsUri(
            lat: mosque.lat,
            lon: mosque.lon,
            label: title,
          );
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        },
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _Message({required this.message, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext ctx) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.md),
            FilledButton.tonal(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    ),
  );
}
