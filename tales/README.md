# More Backgrounds and Events — headless game-scenario tests

Real game scripts on modern-bb-engine through `~/projects/bbm/bbtales` (see its README), the mod zipped from this
working tree. Tests named `XBE-<n>: ...` describe correct behaviour and fail while the bug is open: see
`FOUND_BUGS.md`.

```bash
cd ~/projects/bbm/bbtales
./bbtales.py -j 6 ../xbe/tales                                    # en: 472 tests
./bbtales.py -j 6 --lang en,ru ../xbe/tales                       # both languages: 905 runs
./bbtales.py -r mod_backgrounds_and_events==0.8 ../xbe/tales/tale_core.nut   # the 0.8 release: its bugs fail
```

Exit code 1 while XBE-1 is open.

Seed `bbtest-xbe`, `fresh=1`, vanilla + mod_hooks unless a tale names more:

- `tale_smoke.nut` — `::Tales.smokeTests`: the mod registered, a battle, 2 days, save/load (mod_hooks alone).
- `tale_core.nut` — since 0.8: druids and herbalists in the draft lists of gatherer's huts and herbalist's groves, a
  druid among a gatherer's hut town's recruits, the druid's wage off 9 crowns; the hangman vs criminal event fired at
  night picks the hangman and the criminal and plays through, no hangman scores it 0; with MSU the update check gets
  XBE's GitHub URL and a newer tag becomes an update. Every XBE background recruits with its own background, its
  Excluded are real trait ids, 30 recruits each roll none of them. XBE-1.
- `tale_ru.nut` (`langs: ru`, Rosetta) — the hangman event's title, texts and buttons in Russian, XBE background names,
  every XBE background's good and bad ending, the fallen to XBE weapons' skills.
- `tale_seed.nut` — the campaign seed makes the same map as without XBE (`probe_seed_vanilla.nut` prints it), towns
  get XBE's backgrounds.
- `tale_reforged.nut` (Reforged 0.9.3) — XBE backgrounds' tailored Reforged perk trees.
- `tale_drive.nut` (matrix: vanilla, Reforged, Legends 19.4.23 and 20.0.0) — hiring: XBE drafts in settlements,
  buildings, attached locations, XBE recruits in towns; the events played through; the watchman's scouting. XBE-3,
  XBE-5, XBE-6, XBE-10, XBE-12, XBE-13, XBE-17, XBE-21, XBE-22, XBE-25.
- `tale_guard.nut` (same matrix) — XBE backgrounds' tooltips, start equipment, the leper's hood, the paladin's
  armor, the druid's id, origins' roster and stash, against `lib/golden.nut`. XBE-7, XBE-8, XBE-17, XBE-24, XBE-27.
- `tale_origins.nut` (same matrix) — the four origins started through the menu: limits, spawn, hunters' gear, random
  bros, the famed weapon, falls and game over. XBE-19, XBE-28.
- `tale_legends.nut` (Legends 19.4.23 and 20.0.0) — XBE backgrounds' Legends types, camp modifiers and terrain speed,
  layered armor, queued functions after Legends, perk trees through save and load. XBE-9, XBE-10, XBE-20.
- `tale_saves.nut` (`stages: old -> dev`; vanilla, Reforged, Legends 19.4.23) — campaigns saved under XBE 0.9 load
  under this one as they were: bros, perk trees, company sizes.
- `lib/helpers.nut` — `::XBET`: XBE's background list, a temporary-roster recruit, an active attached location,
  firing the hangman event.
- `lib/golden.nut` — `::XBET.Golden`: values recorded before the Legends compat changes, for `tale_guard.nut`.

On `-r mod_backgrounds_and_events==0.8` the 0.8 bugs fail: no druids at the huts or groves, wage 14, the hangman
event throws on `candidates_town_watchman`, HackMSU fails at load (`RegistrySystem` missing: queued before MSU).
