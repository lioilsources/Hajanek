import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ol1n_telemetry/ol1n_telemetry.dart';

import '../../core/providers.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../player/player_controller.dart';
import '../settings/settings_controller.dart';
import '../voice/voice_controller.dart';
import '../voice/voice_screen.dart';
import 'catalog_controller.dart';
import 'catalog_models.dart';

const _recommended = '_recommended';
const _none = '_none';

/// Background choices for a tale: (id, label), the recommended sound first.
/// The id is [_recommended], [_none] or a preset id.
List<(String, String)> backgroundChoices(Catalog catalog, Tale tale, List<MixPreset> presets) => [
      (_recommended, '${S.detailRecommended}: ${catalog.ambientById(tale.ambient)?.title ?? tale.ambient}'),
      for (final p in presets) (p.id, p.title),
      (_none, S.detailNoBackground),
    ];

const defaultBackground = _recommended;

List<MixLayer> backgroundLayers(String background, Tale tale, List<MixPreset> presets) =>
    switch (background) {
      _recommended => [MixLayer(ambient: tale.ambient, volume: 0.7)],
      _none => const [],
      final id => presets.firstWhere((p) => p.id == id, orElse: () => presets.first).layers,
    };

/// Starts the tale and opens the player; tells the parent when the script
/// can't be loaded.
Future<void> playTale(BuildContext context, WidgetRef ref,
    {required Tale tale, required List<MixLayer> layers, required bool ritual}) async {
  ref.read(settingsProvider.notifier).update((s) => s.copyWith(ritual: ritual));
  final ok = await ref.read(playerProvider.notifier).startTale(tale: tale, layers: layers, ritual: ritual);
  if (!context.mounted) return;
  if (ok) {
    context.push('/player');
  } else {
    Telemetry.errorShown('script_load');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.detailNoScript)));
  }
}

class TaleDetailScreen extends ConsumerStatefulWidget {
  const TaleDetailScreen({super.key, required this.taleId});
  final String taleId;

  @override
  ConsumerState<TaleDetailScreen> createState() => _TaleDetailScreenState();
}

class _TaleDetailScreenState extends ConsumerState<TaleDetailScreen> {
  late bool _ritual = ref.read(settingsProvider).ritual;
  String _background = defaultBackground;

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider).catalog;
    final tale = catalog.tale(widget.taleId);
    if (tale == null) return const Scaffold(body: SizedBox.shrink());

    final presets = [...catalog.presets, ...?ref.watch(userPresetsProvider).value];
    final favourite = ref.watch(favouritesProvider).value?.contains(tale.id) ?? false;
    final voiceId = ref.watch(settingsProvider.select((s) => s.voiceId));
    final voices = voiceChoices(ref.watch(voiceProvider.select((s) => s.voices)), ref.watch(contentLangProvider));
    final choices = backgroundChoices(catalog, tale, presets);

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: S.detailFavourite,
            icon: Icon(favourite ? Icons.star : Icons.star_border,
                color: favourite ? Night.accent : null),
            onPressed: () {
              if (!favourite) Telemetry.feature('favourite');
              ref.read(databaseProvider).setFavourite(tale.id, !favourite);
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: Text(tale.title, style: kidTitleStyle(size: 32)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(S.detailAge(tale.age), style: const TextStyle(color: Night.textDim)),
          ),
          SectionLabel(S.detailVoice),
          ListTile(
            title: Text(voiceLabel(voiceId, voices), style: const TextStyle(fontSize: 18)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/voice'),
          ),
          SectionLabel(S.detailBackground),
          ListTile(
            title: Text(
              choices.firstWhere((c) => c.$1 == _background, orElse: () => choices.first).$2,
              style: const TextStyle(fontSize: 18),
            ),
            trailing: const Icon(Icons.expand_more),
            onTap: () async {
              final picked = await showChoiceSheet<String>(
                context: context,
                title: S.detailBackground,
                choices: [for (final c in choices) c.$1],
                label: (id) => choices.firstWhere((c) => c.$1 == id).$2,
                selected: _background,
              );
              if (picked == null) return;
              if (picked != defaultBackground) Telemetry.feature('background');
              setState(() => _background = picked);
            },
          ),
          SwitchListTile(
            title: Text(S.detailRitual, style: TextStyle(fontSize: 18)),
            subtitle: Text(S.detailRitualSub),
            value: _ritual,
            onChanged: (v) => setState(() => _ritual = v),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(72)),
              icon: const Icon(Icons.play_arrow, size: 32),
              label: Text(S.detailPlay, style: TextStyle(fontSize: 22)),
              onPressed: () => playTale(context, ref,
                  tale: tale, layers: backgroundLayers(_background, tale, presets), ritual: _ritual),
            ),
          ),
        ],
      ),
    );
  }
}
