import 'dart:convert';

import '../../core/script/script.dart';

/// A cloned voice shipped inside the app: its clips of the free Czech tales
/// are assets (`assets/voices/{dir}/{utterance_key}.m4a`), so it works offline
/// from the first start, with no server or pairing. The id is the voice's id
/// on hajanek-api, so the keys are the ones the worker rendered (CONTRACTS §7)
/// and a phone that also has the voice from the server uses those clips.
class BundledVoice {
  const BundledVoice({required this.id, required this.name, required this.dir, required this.lang});
  final String id;
  final String name;
  final String dir;

  /// The tale language the clips are in.
  final String lang;

  String assetPath(String key) => 'assets/voices/$dir/$key.m4a';
}

const bundledVoiceId = '57c7d91e-effc-4730-91c0-2fae05b1e40c';

const bundledVoice = BundledVoice(
  id: bundledVoiceId,
  name: 'Olin',
  dir: 'olin',
  lang: 'cs',
);

/// `asset:` paths make [ClipOutput] play from the app bundle.
const assetClipPrefix = 'asset:';

/// Utterance keys of the free tales of [catalogJson] for [bundledVoice]: the
/// clips that belong in `assets/voices/{dir}/` (tools/bundle_voice.sh).
/// [readScript] reads a catalog path.
Set<String> bundledVoiceKeys(String catalogJson, String Function(String path) readScript) {
  final catalog = jsonDecode(catalogJson) as Map<String, dynamic>;
  return {
    for (final tale in (catalog['tales'] as List).cast<Map<String, dynamic>>())
      if (tale['free'] == true)
        for (final s in (tale['scripts'] as List).cast<Map<String, dynamic>>())
          for (final u in parseScript(readScript(s['path'] as String)).items.whereType<Utterance>())
            u.keyFor(bundledVoice.id),
  };
}
