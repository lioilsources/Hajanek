// Prints the utterance keys (CONTRACTS §7) of the free Czech tales for the
// built-in voice; tools/bundle_voice.sh copies those clips into
// assets/voices/. Run from app/: `dart run tool/bundled_voice_keys.dart`.
import 'dart:io';

import 'package:hajanek/features/voice/bundled_voice.dart';

void main() {
  final keys = bundledVoiceKeys(File('assets/catalog/catalog.json').readAsStringSync(),
      (path) => File('assets/$path').readAsStringSync());
  for (final key in keys) {
    stdout.writeln(key);
  }
}
