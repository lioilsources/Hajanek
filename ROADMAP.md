# ROADMAP — Hajanek

Usínací meditace pro děti na motivy pohádek: Flutter app (iOS, Android, TV), Go API a `forge` (skript → judge → publish)

Rozdíl mezi plánem a skutečným stavem k **31. 12. 2026**, ověřeno proti hlavní větvi repa. Co z repa ověřit nejde, je označené „neověřeno“.

## Stav

- Stav: aktivní
- Poslední commit 2026-12-30
- Sdílené balíčky: telemetrie, žádost o hodnocení; chybí Ol1n Pass

## Zbývá

- [ ] Apple TV: kroky 6–7 plánu — tvOS build podle ADR-004 (3A, `flutter-tvos`, `release-tvos.yml`) a store (ASC tvOS, Play TV); Google TV hotové jen na emulátoru, reálné krabičky čekají (`docs/HAJANEK_TV_PLAN.md` §8–9).
- [ ] TV-3 hlas vypravěče po výběru licencovaného enginu; rozhodnutí §10 (TV bez českého TTS, jukebox/mixér na TV) čekají na Olina (`docs/HAJANEK_TV_PLAN.md`).
- [ ] Placený „Můj hlas“ (IAP, 0,99 $): nic v kódu, blokuje komerční klonovací engine (XTTS-v2 licence) a kapacita Sparku (`docs/IAP_PLAN.md`).
- [ ] Ambient smyčky: ruční poslech 8 smyček, ověřit gapless na iOS/Androidu, defaultně ztlumit vedlejší vrstvy v mixéru (−6 dB) (`docs/adr/ADR-002-ambient-sources.md`).
- [ ] Druhá vlna jazyků (nl, sv, ja, ko …) stejnou cestou jako 1.1.0 (`docs/I18N_PLAN.md`; plán, neověřeno zda zahájeno).
- [ ] Otevřené otázky pro Olina v původním plánu (§8) — většinu uzavírá `docs/adr/ADR-000-mvp-defaults.md`; neověřeno, co zbývá.

## Údržba

Po milníku odškrtni hotové, doplň nové a oprav datum. Podrobnosti patří do plánů, tady je jen výtah.
