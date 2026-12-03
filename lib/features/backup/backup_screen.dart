import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/design/glass_controls.dart';
import '../../core/design/liquid_glass.dart';
import '../../core/design/platform_capabilities.dart';
import '../../core/theme/app_tokens.dart';
import '../../generated/l10n/app_localizations.dart';
import '../settings/settings_section.dart';
import 'worship_backup_io.dart';

/// Export or import Quran worship progress as a JSON file. Opened from Settings.
class BackupScreen extends ConsumerWidget {
  const BackupScreen({super.key});

  @override
  Widget build(BuildContext ctx, WidgetRef ref) {
    final l10n = AppLocalizations.of(ctx);
    final accent = AppColors.accentOf(ctx);
    final textTheme = Theme.of(ctx).textTheme;

    Future<void> showMessage(String message) async {
      if (!ctx.mounted) return;
      ScaffoldMessenger.of(ctx)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }

    Future<void> onExport() async {
      try {
        await shareWorshipBackup(ref);
        await showMessage(l10n.backupExportDone);
      } on Object {
        // User dismissed the share sheet or the platform cancelled.
      }
    }

    Future<void> onImport() async {
      try {
        final backup = await pickWorshipBackup();
        if (backup == null) return;
        if (!ctx.mounted) return;
        final confirmed = await showDialog<bool>(
          context: ctx,
          builder: (dialogCtx) => AlertDialog(
            title: Text(l10n.backupImportConfirmTitle),
            content: Text(l10n.backupImportConfirm),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogCtx, false),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogCtx, true),
                child: Text(l10n.backupImportAction),
              ),
            ],
          ),
        );
        if (confirmed != true) return;
        await applyWorshipBackup(ref, backup);
        await showMessage(l10n.backupImportDone);
      } on FormatException {
        await showMessage(l10n.backupImportFailed);
      } on Object {
        await showMessage(l10n.backupImportFailed);
      }
    }

    return Scaffold(
      extendBodyBehindAppBar: PlatformCapabilities.isApple,
      appBar: GlassTopBar(title: l10n.backup),
      body: ListView(
        padding: EdgeInsets.only(
          top: PlatformCapabilities.isApple
              ? kToolbarHeight + MediaQuery.paddingOf(ctx).top
              : 0,
          bottom: MediaQuery.paddingOf(ctx).bottom + AppSpacing.lg,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(l10n.backupIntro, style: textTheme.bodyMedium),
          ),
          SettingsSection(
            children: [
              PlatformListTile(
                leading: Icon(Icons.upload_outlined, color: accent),
                title: Text(l10n.backupExport),
                trailing: const Icon(Icons.ios_share_outlined),
                onTap: onExport,
              ),
              PlatformListTile(
                leading: Icon(Icons.download_outlined, color: accent),
                title: Text(l10n.backupImport),
                trailing: const Icon(Icons.chevron_right),
                onTap: onImport,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
