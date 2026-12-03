import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/design/glass_controls.dart';
import '../../core/design/liquid_glass.dart';
import '../../core/design/platform_capabilities.dart';
import '../../core/theme/app_tokens.dart';
import '../../generated/l10n/app_localizations.dart';
import '../settings/settings_section.dart';
import 'murattal.dart';
import 'murattal_download.dart';

/// Lists on-disk murattal size per reciter and offers delete.
class MurattalStorageScreen extends ConsumerWidget {
  const MurattalStorageScreen({super.key});

  @override
  Widget build(BuildContext ctx, WidgetRef ref) {
    final l10n = AppLocalizations.of(ctx);
    final languageCode = Localizations.localeOf(ctx).languageCode;
    final catalog = ref.watch(murattalCatalogProvider).value;
    final tick = ref.watch(murattalStorageTickProvider);
    final store = ref.watch(murattalDownloadStoreProvider);

    return Scaffold(
      extendBodyBehindAppBar: PlatformCapabilities.isApple,
      appBar: GlassTopBar(title: l10n.murattalStorage),
      body: catalog == null
          ? const Center(child: AdaptiveSpinner())
          : FutureBuilder<List<_ReciterStorageRow>>(
              // [tick] forces a rebuild after downloads / deletes.
              key: ValueKey(tick),
              future: () async {
                final rows = <_ReciterStorageRow>[];
                for (final reciter in catalog.reciters) {
                  final bytes = await store.reciterBytes(reciter.id);
                  if (bytes > 0) {
                    rows.add(
                      _ReciterStorageRow(reciter: reciter, bytes: bytes),
                    );
                  }
                }
                return rows;
              }(),
              builder: (ctx, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: AdaptiveSpinner());
                }
                final rows = snapshot.requireData;
                if (rows.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Text(
                        l10n.murattalStorageEmpty,
                        textAlign: TextAlign.center,
                        style: Theme.of(ctx).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  );
                }
                return ListView(
                  children: [
                    SettingsSection(
                      children: [
                        for (final row in rows)
                          PlatformListTile(
                            leading: Icon(
                              Icons.folder_outlined,
                              color: AppColors.accentOf(ctx),
                            ),
                            title: Text(row.reciter.nameFor(languageCode)),
                            subtitle: Text(formatMurattalBytes(row.bytes)),
                            trailing: IconButton(
                              tooltip: l10n.murattalDeleteDownloads,
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () async {
                                final confirmed = await showDialog<bool>(
                                  context: ctx,
                                  builder: (dialogCtx) => AlertDialog(
                                    title: Text(l10n.murattalDeleteDownloads),
                                    content: Text(
                                      l10n.murattalDeleteDownloadsConfirm(
                                        row.reciter.nameFor(languageCode),
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(dialogCtx, false),
                                        child: Text(l10n.cancel),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(dialogCtx, true),
                                        child: Text(
                                          l10n.murattalDeleteDownloads,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirmed != true) return;
                                await ref
                                    .read(murattalDownloadControllerProvider)
                                    .deleteReciter(row.reciter.id);
                              },
                            ),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class _ReciterStorageRow {
  const _ReciterStorageRow({required this.reciter, required this.bytes});

  final Reciter reciter;
  final int bytes;
}
