#!/usr/bin/env bash
# Copies the built-in voice's clips of the free Czech tales from hajanek-api
# on JODA into app/assets/voices/olin/ (app/lib/features/voice/bundled_voice.dart).
# Run after a free tale's script changed and the voice was re-rendered for it;
# app/test/bundled_voice_test.dart fails until then.
set -euo pipefail
cd "$(dirname "$0")/../app"

voice=$(sed -n "s/^const bundledVoiceId = '\(.*\)';/\1/p" lib/features/voice/bundled_voice.dart)
out=assets/voices/olin
keys=$(mktemp)
trap 'rm -f "$keys"' EXIT

dart run tool/bundled_voice_keys.dart 2>/dev/null > "$keys"
echo "$(wc -l < "$keys" | tr -d ' ') clips for voice $voice"

rm -rf "$out" && mkdir -p "$out"
sed 's/$/.m4a/' "$keys" | ssh joda \
  "docker exec -i hajanek-api sh -c 'cd /data/files/voices/$voice/clips && xargs ls 2>/dev/null | tar -cf - -T -'" |
  tar -xf - -C "$out"

missing=$(comm -23 <(sort "$keys") <(ls "$out" | sed 's/\.m4a$//' | sort) | wc -l | tr -d ' ')
echo "copied $(ls "$out" | wc -l | tr -d ' '), missing $missing ($(du -sh "$out" | cut -f1))"
[ "$missing" = 0 ] || { echo "render the free tales for $voice first" >&2; exit 1; }
