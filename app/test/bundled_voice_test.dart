import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hajanek/core/script/script.dart';
import 'package:hajanek/features/player/system_tts.dart';
import 'package:hajanek/features/player/voice_source.dart';
import 'package:hajanek/features/settings/settings_controller.dart';
import 'package:hajanek/features/voice/bundled_voice.dart';
import 'package:hajanek/features/voice/voice_api.dart';
import 'package:hajanek/features/voice/voice_controller.dart';

import 'sequencer_test.dart' show FakeClips, FakeVoice;

void main() {
  String catalog() => File('assets/catalog/catalog.json').readAsStringSync();
  String read(String path) => File('assets/$path').readAsStringSync();
  final bundledDir = Directory('assets/voices/${bundledVoice.dir}');

  test('the bundled clips cover every free Czech tale (else run tools/bundle_voice.sh)', () {
    final keys = bundledVoiceKeys(catalog(), read);
    expect(keys, isNotEmpty);
    final missing = [for (final k in keys) if (!File(bundledVoice.assetPath(k)).existsSync()) k];
    expect(missing, isEmpty, reason: '${missing.length} of ${keys.length} clips missing');
    // Nothing stale: every bundled clip belongs to a current free tale.
    final extra = [
      for (final f in bundledDir.listSync())
        if (!keys.contains(f.uri.pathSegments.last.replaceAll('.m4a', ''))) f.path,
    ];
    expect(extra, isEmpty);
  });

  test('the built-in voice plays bundled clips; files of the same voice win', () async {
    final u = parseScript(read('scripts/budulinek.10.md')).items.whereType<Utterance>().first;
    final key = u.keyFor(bundledVoice.id);
    final asset = bundledVoice.assetPath(key);
    ClonedVoiceSource source({required bool file}) => ClonedVoiceSource(
          voiceId: bundledVoice.id,
          clipDir: '/clips/${bundledVoice.id}',
          output: FakeClips(),
          fallback: FakeVoice(),
          exists: (_) => file,
          bundled: {asset},
          assetFor: bundledVoice.assetPath,
        );
    expect(source(file: false).clipPath(u), '$assetClipPrefix$asset');
    expect(source(file: true).clipPath(u), '/clips/${bundledVoice.id}/$key.m4a');

    final other = parseScript(read('scripts/snehurka.10.md')).items.whereType<Utterance>();
    final paidOnly = other.where((x) => !File(bundledVoice.assetPath(x.keyFor(bundledVoice.id))).existsSync());
    expect(paidOnly, isNotEmpty, reason: 'a paid tale has sentences the bundle lacks');
    expect(source(file: false).hasClip(paidOnly.first), isFalse);
  });

  test('the built-in voice is the default, also for settings saved before it', () {
    expect(const AppSettings().voiceId, bundledVoice.id);
    expect(AppSettings.fromValues(const {}).voiceId, bundledVoice.id);
    expect(AppSettings.fromValues(const {'voice_id': systemVoiceId}).voiceId, bundledVoice.id);
    // Chosen after the built-in voice came: kept.
    final chosen = const AppSettings().copyWith(voiceId: systemVoiceId).toValues();
    expect(AppSettings.fromValues(chosen).voiceId, systemVoiceId);
    expect(AppSettings.fromValues(const {'voice_id': 'v1'}).voiceId, 'v1');
  });

  test('voice choices: built-in first in Czech, once, not in other languages', () {
    const own = LocalVoice(id: 'v1', name: 'Máma', status: VoiceStatus.ready);
    expect([for (final v in voiceChoices(const [own], 'cs')) v.id], [bundledVoice.id, 'v1']);
    expect(voiceChoices(const [own], 'cs').first.owned, isFalse);
    expect([for (final v in voiceChoices(const [own], 'en')) v.id], ['v1']);
    const fromServer = LocalVoice(id: bundledVoiceId, name: 'Olin', status: VoiceStatus.ready, owned: false);
    expect([for (final v in voiceChoices(const [fromServer], 'cs')) v.id], [bundledVoice.id]);
  });
}
