import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/strings.dart';
import '../../core/theme.dart';
import '../player/system_tts.dart';
import '../settings/settings_controller.dart';
import '../voice/pairing_dialog.dart';
import '../voice/voice_controller.dart';
import '../voice/voice_screen.dart';
import 'tv_widgets.dart';

/// TV voice choice. No recording: the parent's voice comes from the phone
/// through pairing (CONTRACTS §6).
class TvVoiceScreen extends ConsumerStatefulWidget {
  const TvVoiceScreen({super.key});

  @override
  ConsumerState<TvVoiceScreen> createState() => _TvVoiceScreenState();
}

class _TvVoiceScreenState extends ConsumerState<TvVoiceScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(voiceProvider.notifier)
        ..startPolling()
        ..refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final voices = ref.watch(voiceProvider);
    final selected = ref.watch(settingsProvider.select((s) => s.voiceId));
    final czech = ref.watch(systemVoiceAvailableProvider).value;
    void select(String id) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(voiceId: id));

    Widget choice(String key, String title, String sub, String id, {bool autofocus = false}) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TvButton(
            key: ValueKey(key),
            autofocus: autofocus,
            onPressed: () => select(id),
            child: Row(
              children: [
                SizedBox(
                  width: 40,
                  child: id == selected ? const Icon(Icons.check, color: Night.accent) : null,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: Tv.text)),
                      Text(sub, style: const TextStyle(color: Night.textDim, fontSize: Tv.textSmall)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );

    return TvPage(
      title: Text(S.voiceTitle, style: TextStyle(fontSize: Tv.title)),
      actions: [
        if (ref.watch(voiceCloningProvider))
          TvButton.icon(
            key: const ValueKey('tv-pair'),
            icon: Icons.phonelink,
            label: S.pairTitle,
            onPressed: () => showDialog<void>(context: context, builder: (_) => const PairingDialog()),
          ),
      ],
      child: ListView(
        clipBehavior: Clip.none,
        padding: const EdgeInsets.only(bottom: 48),
        children: [
          choice('voice-system', S.voiceSystemTv,
              czech == false ? S.voiceHintTitleTv : S.voiceSystemTvSub, systemVoiceId,
              autofocus: true),
          for (final v in voiceChoices(voices.voices, ref.watch(contentLangProvider)))
            choice('voice-${v.id}', v.name, voiceStatusText(v), v.id),
          if (czech == false || ref.watch(voiceCloningProvider)) ...[
            const SizedBox(height: 12),
            Text(
              czech == false ? S.voiceHintTv : S.voiceParentTvHint,
              style: const TextStyle(color: Night.textDim, fontSize: Tv.textSmall),
            ),
          ],
          if (voices.message != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(voices.message!, style: const TextStyle(color: Night.textDim, fontSize: Tv.textSmall)),
            ),
        ],
      ),
    );
  }
}
