import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/murattal/murattal.dart';
import '../../features/murattal/murattal_player.dart';
import '../../features/recitation/recitation.dart';
import '../../features/recitation/recitation_player.dart';
import '../../generated/l10n/app_localizations.dart';
import '../constants/app_colors.dart';
import '../theme/app_tokens.dart';

/// Play, slow and repeat for one Arabic text. Hidden when that text has no
/// bundled clip and no Quran passage.
class RecitationPlayButton extends ConsumerWidget {
  final String itemKey;

  const RecitationPlayButton({super.key, required this.itemKey});

  @override
  Widget build(BuildContext ctx, WidgetRef ref) {
    final catalog = ref.watch(recitationCatalogProvider).value;
    final clip = catalog?[itemKey];
    if (clip == null) return const SizedBox.shrink();
    if (clip.isQuran && !ref.watch(murattalFeatureProvider)) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(ctx);
    final accent = AppColors.accentOf(ctx);
    final recitation = ref.watch(recitationPlayerProvider);
    final murattal = clip.isQuran ? ref.watch(murattalPlayerProvider) : null;
    final playing = clip.isQuran
        ? murattal!.playing &&
              murattal.ayah != null &&
              murattal.ayah!.surah == clip.quranFrom!.surah &&
              murattal.ayah!.ayah >= clip.quranFrom!.ayah &&
              murattal.ayah!.ayah <= clip.quranTo!.ayah
        : recitation.key == itemKey && recitation.playing;
    final slow = recitation.slow;

    Future<void> toggle() async {
      if (clip.isQuran) {
        await ref.read(recitationPlayerProvider.notifier).stop();
        final player = ref.read(murattalPlayerProvider.notifier);
        if (playing) {
          await player.pause();
        } else if (murattal!.ayah == clip.quranFrom && !murattal.playing) {
          await player.resume();
        } else {
          await player.playAyahRange(
            clip.quranFrom!,
            clip.quranTo!,
            slow: slow,
            repeat: recitation.repeat,
          );
        }
        return;
      }
      await ref.read(murattalPlayerProvider.notifier).stop();
      await ref.read(recitationPlayerProvider.notifier).toggle(itemKey);
    }

    Future<void> setSlow() async {
      final next = !slow;
      await ref.read(recitationPlayerProvider.notifier).setSlow(next);
      if (clip.isQuran && playing) {
        await ref
            .read(murattalPlayerProvider.notifier)
            .setPlaybackSpeed(next ? recitationSlowRate : 1);
      }
    }

    Future<void> setRepeat() async {
      final next = !recitation.repeat;
      ref.read(recitationPlayerProvider.notifier).setRepeat(next);
      if (clip.isQuran && playing) {
        await ref
            .read(murattalPlayerProvider.notifier)
            .setSessionRepeat(
              repeat: next,
              start: clip.quranFrom!.ayah,
              end: clip.quranTo!.ayah,
            );
      }
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: playing ? l10n.recitationPause : l10n.recitationPlay,
          onPressed: toggle,
          icon: Icon(
            playing ? Icons.pause_circle_filled : Icons.play_circle_fill,
            color: accent,
          ),
        ),
        IconButton(
          tooltip: l10n.recitationSlow,
          onPressed: setSlow,
          icon: Icon(
            Icons.slow_motion_video,
            color: slow ? accent : Theme.of(ctx).colorScheme.onSurfaceVariant,
          ),
        ),
        IconButton(
          tooltip: l10n.recitationRepeat,
          onPressed: setRepeat,
          icon: Icon(
            recitation.repeat ? Icons.repeat_one : Icons.repeat,
            color: recitation.repeat
                ? accent
                : Theme.of(ctx).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: AppSpacing.xxs),
      ],
    );
  }
}
